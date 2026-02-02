import sys
import os

# A simple list of legal keywords to search for.
# We can easily add more to this list later.
LEGAL_KEYWORDS = [
    "indemnify",
    "liability",
    "warranty",
    "jurisdiction",
    "arbitration",
    "severability",
    "confidential",
    "whereas",
    "heretofore",
    "force majeure",
]

def scan_document(file_path):
    """
    Scans a document for a predefined list of legal keywords.
    """
    print(f"🔍 Scanning document: {file_path}\n")

    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read().lower()  # Read file and convert to lowercase
    except FileNotFoundError:
        print(f"❌ Error: The file '{file_path}' was not found.")
        return
    except Exception as e:
        print(f"❌ An unexpected error occurred: {e}")
        return

    found_keywords = {}
    for keyword in LEGAL_KEYWORDS:
        count = content.count(keyword)
        if count > 0:
            found_keywords[keyword] = count

    if not found_keywords:
        print("✅ No specific legal keywords from our list were found.")
    else:
        print("---------- Report ----------")
        print("Found the following keywords:")
        # Sort by count, descending
        for keyword, count in sorted(found_keywords.items(), key=lambda item: item[1], reverse=True):
            print(f"- '{keyword}': {count} time(s)")
        print("--------------------------")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python legal_scanner.py <path_to_file>")
        sys.exit(1)

    file_to_scan = sys.argv[1]
    scan_document(file_to_scan)
