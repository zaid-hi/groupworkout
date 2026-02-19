import os
from dotenv import load_dotenv

load_dotenv()

SKOOL_EMAIL = os.getenv("SKOOL_EMAIL")
SKOOL_PASSWORD = os.getenv("SKOOL_PASSWORD")

GOOGLE_API_KEY = os.getenv("GOOGLE_API_KEY")
GOOGLE_CSE_ID = os.getenv("GOOGLE_CSE_ID")

ANTHROPIC_API_KEY = os.getenv("ANTHROPIC_API_KEY")

# Playwright browser state storage (keeps you logged in between runs)
BROWSER_STATE_DIR = os.path.join(os.path.dirname(__file__), "playwright_state")
