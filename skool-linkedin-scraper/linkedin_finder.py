"""
Google Custom Search API integration to find LinkedIn profiles,
plus Claude-based relevance matching.
"""

import re
import requests
import anthropic
import config


def search_linkedin(name: str, context_keywords: list[str] = None) -> list[dict]:
    """
    Search Google for a person's LinkedIn profile.

    Args:
        name: Full name (e.g., "John Wellington")
        context_keywords: Optional terms to add to the search (e.g., ["sales", "founder"])

    Returns:
        List of search results, each with "title", "link", "snippet".
    """
    query = f'"{name}" LinkedIn'
    if context_keywords:
        query += " " + " ".join(context_keywords)

    url = "https://www.googleapis.com/customsearch/v1"
    params = {
        "key": config.GOOGLE_API_KEY,
        "cx": config.GOOGLE_CSE_ID,
        "q": query,
        "num": 5,
    }

    resp = requests.get(url, params=params, timeout=15)
    resp.raise_for_status()
    data = resp.json()

    results = []
    for item in data.get("items", []):
        link = item.get("link", "")
        results.append({
            "title": item.get("title", ""),
            "link": link,
            "snippet": item.get("snippet", ""),
            "is_linkedin": "linkedin.com/in/" in link,
        })

    return results


def _extract_linkedin_results(search_results: list[dict]) -> list[dict]:
    """Filter to only LinkedIn profile URLs."""
    return [r for r in search_results if r["is_linkedin"]]


def match_relevance(
    name: str,
    community_context: str,
    search_results: list[dict],
) -> dict | None:
    """
    Use Claude to determine which LinkedIn result (if any) is the right person.

    Args:
        name: The person's name from Skool.
        community_context: Description of the community (e.g., "B2B sales community
            for founders, sales leaders, and SDRs").
        search_results: Google search results to evaluate.

    Returns:
        The best matching result dict with an added "relevance_reasoning" field,
        or None if no good match.
    """
    linkedin_results = _extract_linkedin_results(search_results)
    if not linkedin_results:
        return None

    # Format results for the LLM
    results_text = ""
    for i, r in enumerate(linkedin_results, 1):
        results_text += (
            f"Result {i}:\n"
            f"  Title: {r['title']}\n"
            f"  URL: {r['link']}\n"
            f"  Snippet: {r['snippet']}\n\n"
        )

    prompt = f"""I'm looking for the LinkedIn profile of a person named "{name}" who is a member of an online community.

Community context: {community_context}

Here are the LinkedIn search results I found:

{results_text}

Your task:
1. Determine which result (if any) most likely belongs to this person.
2. The match should be based on:
   - Name match (exact or very close)
   - Relevance to the community context (role, industry, interests)
3. If none of the results are a confident match, say "NO_MATCH".

Respond in this exact format:
MATCH: <result number or NO_MATCH>
CONFIDENCE: <high/medium/low>
REASONING: <one sentence explaining why>"""

    client = anthropic.Anthropic(api_key=config.ANTHROPIC_API_KEY)
    response = client.messages.create(
        model="claude-sonnet-4-5-20250929",
        max_tokens=300,
        messages=[{"role": "user", "content": prompt}],
    )

    reply = response.content[0].text.strip()

    # Parse the response
    match_line = ""
    confidence = ""
    reasoning = ""

    for line in reply.split("\n"):
        line = line.strip()
        if line.startswith("MATCH:"):
            match_line = line.replace("MATCH:", "").strip()
        elif line.startswith("CONFIDENCE:"):
            confidence = line.replace("CONFIDENCE:", "").strip().lower()
        elif line.startswith("REASONING:"):
            reasoning = line.replace("REASONING:", "").strip()

    if "NO_MATCH" in match_line.upper():
        return None

    # Extract the result number
    match_num = re.search(r"(\d+)", match_line)
    if not match_num:
        return None

    idx = int(match_num.group(1)) - 1
    if idx < 0 or idx >= len(linkedin_results):
        return None

    best = linkedin_results[idx].copy()
    best["confidence"] = confidence
    best["relevance_reasoning"] = reasoning
    return best


def find_linkedin_profile(
    name: str,
    community_context: str,
    context_keywords: list[str] = None,
) -> dict:
    """
    Full pipeline: search Google → filter LinkedIn → match with LLM.

    Args:
        name: Person's name.
        community_context: Description of the Skool community.
        context_keywords: Optional extra search terms.

    Returns:
        Dict with name, linkedin_url, title, confidence, reasoning, matched.
    """
    result = {
        "name": name,
        "linkedin_url": "",
        "linkedin_title": "",
        "confidence": "",
        "reasoning": "",
        "matched": False,
    }

    try:
        search_results = search_linkedin(name, context_keywords)
    except Exception as e:
        result["reasoning"] = f"Search error: {e}"
        return result

    if not search_results:
        result["reasoning"] = "No Google results found."
        return result

    try:
        match = match_relevance(name, community_context, search_results)
    except Exception as e:
        result["reasoning"] = f"Matching error: {e}"
        return result

    if match:
        result["linkedin_url"] = match["link"]
        result["linkedin_title"] = match["title"]
        result["confidence"] = match.get("confidence", "")
        result["reasoning"] = match.get("relevance_reasoning", "")
        result["matched"] = True

    return result
