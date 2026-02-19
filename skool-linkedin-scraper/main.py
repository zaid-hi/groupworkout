#!/usr/bin/env python3
"""
Skool → LinkedIn Finder

Scrapes members from a Skool.com community and finds their LinkedIn profiles
using Google Custom Search + Claude-based relevance matching.

Usage:
    python main.py --community sales-accelerator \
                   --context "B2B sales community for founders, SDRs, and sales leaders" \
                   --keywords sales founder SDR

    python main.py --community sales-accelerator \
                   --mode reactions \
                   --context "B2B sales community" \
                   --output results.csv
"""

import argparse
import csv
import os
import sys
import time

from skool_scraper import scrape
from linkedin_finder import find_linkedin_profile


def write_csv(results: list[dict], output_path: str):
    """Write results to CSV."""
    fieldnames = [
        "name",
        "source",
        "linkedin_url",
        "linkedin_title",
        "confidence",
        "reasoning",
        "matched",
    ]

    os.makedirs(os.path.dirname(output_path) or ".", exist_ok=True)

    with open(output_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        for row in results:
            writer.writerow({k: row.get(k, "") for k in fieldnames})

    print(f"\n[output] Results saved to: {output_path}")


def main():
    parser = argparse.ArgumentParser(
        description="Scrape Skool.com community members and find their LinkedIn profiles."
    )
    parser.add_argument(
        "--community",
        required=True,
        help="Skool community slug (e.g., 'sales-accelerator')",
    )
    parser.add_argument(
        "--context",
        required=True,
        help="Description of the community for relevance matching "
             "(e.g., 'B2B sales community for founders and SDRs')",
    )
    parser.add_argument(
        "--keywords",
        nargs="*",
        default=None,
        help="Extra keywords to refine Google search (e.g., 'sales founder SDR')",
    )
    parser.add_argument(
        "--mode",
        choices=["auto", "members", "reactions"],
        default="auto",
        help="Scraping mode: 'members' (members page), 'reactions' (post likes/comments), "
             "'auto' (try members first, fall back to reactions). Default: auto",
    )
    parser.add_argument(
        "--max-members",
        type=int,
        default=200,
        help="Max number of members to scrape. Default: 200",
    )
    parser.add_argument(
        "--max-posts",
        type=int,
        default=10,
        help="Max posts to scan in reactions mode. Default: 10",
    )
    parser.add_argument(
        "--output",
        default="output/results.csv",
        help="Output CSV path. Default: output/results.csv",
    )
    parser.add_argument(
        "--delay",
        type=float,
        default=1.0,
        help="Delay in seconds between Google searches (to respect rate limits). Default: 1.0",
    )
    parser.add_argument(
        "--skip-scrape",
        action="store_true",
        help="Skip scraping and read names from an existing CSV (must have a 'name' column).",
    )
    parser.add_argument(
        "--input-csv",
        default=None,
        help="Path to input CSV with names (used with --skip-scrape).",
    )

    args = parser.parse_args()

    # --- Step 1: Get member names ---
    if args.skip_scrape:
        if not args.input_csv:
            print("Error: --input-csv is required when using --skip-scrape")
            sys.exit(1)
        print(f"[main] Reading names from: {args.input_csv}")
        members = []
        with open(args.input_csv, "r", encoding="utf-8") as f:
            reader = csv.DictReader(f)
            for row in reader:
                members.append({
                    "name": row["name"],
                    "source": row.get("source", "csv_import"),
                })
    else:
        print(f"[main] Scraping Skool community: {args.community} (mode: {args.mode})")
        members = scrape(
            community_slug=args.community,
            mode=args.mode,
            max_members=args.max_members,
            max_posts=args.max_posts,
        )

    if not members:
        print("[main] No members found. Exiting.")
        sys.exit(0)

    print(f"[main] Found {len(members)} members. Starting LinkedIn search...\n")

    # --- Step 2: Find LinkedIn profiles ---
    results = []
    matched_count = 0

    for i, member in enumerate(members, 1):
        name = member["name"]
        print(f"[{i}/{len(members)}] Searching: {name}...", end=" ", flush=True)

        profile = find_linkedin_profile(
            name=name,
            community_context=args.context,
            context_keywords=args.keywords,
        )
        profile["source"] = member.get("source", "")

        if profile["matched"]:
            matched_count += 1
            print(f"MATCH ({profile['confidence']}) → {profile['linkedin_url']}")
        else:
            reason = profile.get("reasoning", "No match")
            print(f"no match — {reason}")

        results.append(profile)

        # Rate limiting
        if i < len(members):
            time.sleep(args.delay)

    # --- Step 3: Output ---
    write_csv(results, args.output)

    print(f"\n{'='*60}")
    print(f"  Total members scraped : {len(members)}")
    print(f"  LinkedIn matches      : {matched_count}")
    print(f"  Match rate            : {matched_count/len(members)*100:.1f}%")
    print(f"  Results saved to      : {args.output}")
    print(f"{'='*60}")


if __name__ == "__main__":
    main()
