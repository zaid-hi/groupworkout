"""
Skool.com community member scraper using Playwright.

Supports two modes:
1. Members page scraping (if the community exposes a members tab)
2. Post reactions scraping (fallback when members page is restricted)
"""

import os
import json
from playwright.sync_api import sync_playwright, TimeoutError as PlaywrightTimeout
import config


def _ensure_state_dir():
    os.makedirs(config.BROWSER_STATE_DIR, exist_ok=True)


def _state_path():
    return os.path.join(config.BROWSER_STATE_DIR, "state.json")


def login(page):
    """Log into skool.com and save session state."""
    print("[skool] Logging in...")
    page.goto("https://www.skool.com/login")
    page.wait_for_load_state("networkidle")

    page.fill('input[name="email"]', config.SKOOL_EMAIL)
    page.fill('input[name="password"]', config.SKOOL_PASSWORD)
    page.click('button[type="submit"]')

    # Wait for redirect after login (dashboard or community page)
    page.wait_for_url("**/skool.com/**", timeout=30000)
    page.wait_for_load_state("networkidle")
    print("[skool] Logged in successfully.")


def scrape_members_page(community_slug: str, max_members: int = 200) -> list[dict]:
    """
    Scrape the members tab of a Skool community.

    Args:
        community_slug: The community URL slug (e.g., "sales-accelerator")
        max_members: Maximum number of members to collect.

    Returns:
        List of dicts with "name" (and optionally "bio" if visible).
    """
    _ensure_state_dir()
    members = []

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)

        # Reuse saved session if available
        state_file = _state_path()
        if os.path.exists(state_file):
            context = browser.new_context(storage_state=state_file)
        else:
            context = browser.new_context()

        page = context.new_page()

        # Check if we need to log in
        page.goto(f"https://www.skool.com/{community_slug}/members")
        page.wait_for_load_state("networkidle")

        if "/login" in page.url:
            login(page)
            page.goto(f"https://www.skool.com/{community_slug}/members")
            page.wait_for_load_state("networkidle")

        # Save session state for future runs
        context.storage_state(path=state_file)

        print(f"[skool] Scraping members page for: {community_slug}")

        # Scroll and collect members
        seen_names = set()
        stale_rounds = 0

        while len(members) < max_members and stale_rounds < 5:
            # Skool member cards typically have a name element
            # The exact selector may vary — these cover common patterns
            name_elements = page.query_selector_all(
                '[data-testid="member-name"], '
                '.styled-member-name, '
                'a[href*="/u/"] span, '
                'div[class*="member"] span[class*="name"], '
                'div[class*="Member"] span'
            )

            new_count = 0
            for el in name_elements:
                name = el.inner_text().strip()
                if name and name not in seen_names:
                    seen_names.add(name)
                    members.append({"name": name, "source": "members_page"})
                    new_count += 1

            if new_count == 0:
                stale_rounds += 1
            else:
                stale_rounds = 0

            # Scroll down to load more
            page.evaluate("window.scrollBy(0, 800)")
            page.wait_for_timeout(1500)

        print(f"[skool] Collected {len(members)} members from members page.")
        context.storage_state(path=state_file)
        browser.close()

    return members[:max_members]


def scrape_post_reactions(
    community_slug: str,
    max_posts: int = 10,
    max_members: int = 200,
) -> list[dict]:
    """
    Fallback: scrape names from people who reacted to (liked) posts.
    Use this when the community doesn't expose a public members list.

    Args:
        community_slug: The community URL slug.
        max_posts: How many posts to scan for reactions.
        max_members: Maximum unique names to collect.

    Returns:
        List of dicts with "name" and "source".
    """
    _ensure_state_dir()
    members = []
    seen_names = set()

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)

        state_file = _state_path()
        if os.path.exists(state_file):
            context = browser.new_context(storage_state=state_file)
        else:
            context = browser.new_context()

        page = context.new_page()

        # Navigate to community feed
        page.goto(f"https://www.skool.com/{community_slug}")
        page.wait_for_load_state("networkidle")

        if "/login" in page.url:
            login(page)
            page.goto(f"https://www.skool.com/{community_slug}")
            page.wait_for_load_state("networkidle")

        context.storage_state(path=state_file)
        print(f"[skool] Scraping post reactions for: {community_slug}")

        # Collect post links from the feed
        post_links = []
        stale_rounds = 0

        while len(post_links) < max_posts and stale_rounds < 5:
            links = page.query_selector_all('a[href*="/post/"]')
            new_count = 0
            for link in links:
                href = link.get_attribute("href")
                if href and href not in post_links:
                    post_links.append(href)
                    new_count += 1

            if new_count == 0:
                stale_rounds += 1
            else:
                stale_rounds = 0

            page.evaluate("window.scrollBy(0, 800)")
            page.wait_for_timeout(1500)

        post_links = post_links[:max_posts]
        print(f"[skool] Found {len(post_links)} posts to scan.")

        # Visit each post and scrape reaction names
        for i, href in enumerate(post_links):
            if len(members) >= max_members:
                break

            url = href if href.startswith("http") else f"https://www.skool.com{href}"
            print(f"[skool] Scanning post {i + 1}/{len(post_links)}: {url}")

            try:
                page.goto(url)
                page.wait_for_load_state("networkidle")
            except PlaywrightTimeout:
                print(f"[skool] Timeout loading post, skipping.")
                continue

            # Click the likes/reactions button to open the list
            like_buttons = page.query_selector_all(
                'button[aria-label*="like"], '
                'button[class*="like"], '
                'div[class*="reaction"] button, '
                'span[class*="like-count"]'
            )
            for btn in like_buttons:
                try:
                    btn.click()
                    page.wait_for_timeout(1500)
                except Exception:
                    continue

            # Also collect names from comments on the post
            name_elements = page.query_selector_all(
                'a[href*="/u/"] span, '
                'div[class*="comment"] a[href*="/u/"], '
                'div[class*="reaction-list"] span, '
                'div[class*="modal"] a[href*="/u/"] span'
            )

            for el in name_elements:
                name = el.inner_text().strip()
                if name and name not in seen_names and len(name.split()) >= 2:
                    seen_names.add(name)
                    members.append({"name": name, "source": "post_reactions"})

        print(f"[skool] Collected {len(members)} unique names from post reactions.")
        context.storage_state(path=state_file)
        browser.close()

    return members[:max_members]


def scrape(
    community_slug: str,
    mode: str = "auto",
    max_members: int = 200,
    max_posts: int = 10,
) -> list[dict]:
    """
    Main entry point. Tries members page first, falls back to post reactions.

    Args:
        community_slug: e.g. "sales-accelerator"
        mode: "members", "reactions", or "auto" (try members first, fall back)
        max_members: Max names to collect.
        max_posts: Max posts to scan (reactions mode only).

    Returns:
        List of {"name": str, "source": str} dicts.
    """
    if mode == "members":
        return scrape_members_page(community_slug, max_members)
    elif mode == "reactions":
        return scrape_post_reactions(community_slug, max_posts, max_members)
    else:
        # Auto: try members page first
        results = scrape_members_page(community_slug, max_members)
        if len(results) < 5:
            print("[skool] Members page returned few results, trying post reactions...")
            reactions = scrape_post_reactions(community_slug, max_posts, max_members)
            # Merge, avoiding duplicates
            existing = {m["name"] for m in results}
            for m in reactions:
                if m["name"] not in existing:
                    results.append(m)
                    existing.add(m["name"])
        return results[:max_members]
