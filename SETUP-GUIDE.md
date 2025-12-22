# Complete Setup Guide - Browser Automation on Both Devices

## What You Have Now

### Phone (Android/Termux) ✅
**Web Scraper MCP Server** - Works NOW on your phone!
- 10 powerful web scraping tools
- No browser needed
- Extract data, scrape pages, download files, make API calls

### Surface (Windows)
**Playwright MCP Server** - Full browser automation
- 21 browser automation tools
- Visible browser control (watch it work!)
- Chrome, Firefox, Safari support

---

## PHONE SETUP (Already Done!)

### What's Installed
✅ web-scraper-mcp-server.js
✅ Dependencies installed (cheerio, node-fetch)
✅ Configured in Claude Code

### Test It NOW

```bash
claude

# Then try:
"Scrape the top headlines from news.ycombinator.com"
"Get all links from reddit.com"
"Fetch the HTML from example.com"
```

### Phone Capabilities (10 Tools)

1. **fetch_page** - Get HTML from any URL
2. **scrape_data** - Extract data using CSS selectors
3. **get_links** - Get all links from a page
4. **scrape_table** - Extract table data
5. **search_text** - Find specific text on pages
6. **get_metadata** - Get page title, description, og tags
7. **download_file** - Download any file
8. **post_request** - Submit forms, call APIs
9. **api_request** - Full HTTP client (GET, POST, PUT, DELETE)
10. **scrape_images** - Extract all image URLs

### Phone Examples

**Scrape product prices:**
```
"Go to amazon.com/s?k=laptop and extract all product titles and prices"
```

**Get news headlines:**
```
"Fetch headlines from news.ycombinator.com using selector '.titleline > a'"
```

**Download a file:**
```
"Download https://example.com/file.pdf to my-file.pdf"
```

**API request:**
```
"Make a POST request to https://api.example.com/data with {user: 'test'}"
```

**Extract table data:**
```
"Scrape the table from wikipedia.org/wiki/List_of_countries"
```

---

## SURFACE SETUP (Do This on Your Surface)

### Files to Copy to Surface

Copy these files from your phone to your Surface:
1. `playwright-mcp-server.js`
2. `package.json`

Or download them from wherever you store files.

### Installation Steps

1. **Install Node.js** (if not installed)
   - Download from nodejs.org
   - Version 18 or higher

2. **Create a folder for the MCP server**
   ```bash
   mkdir C:\playwright-mcp
   cd C:\playwright-mcp
   ```

3. **Copy the files**
   - Put `playwright-mcp-server.js` and `package.json` in this folder

4. **Install dependencies**
   ```bash
   npm install
   ```

5. **Install browsers**
   ```bash
   npx playwright install chromium

   # Optional: Install Firefox and Safari too
   npx playwright install firefox webkit
   ```

6. **Configure in Claude Code**
   ```bash
   claude mcp add --transport stdio playwright -- node C:\playwright-mcp\playwright-mcp-server.js
   ```

7. **Test it!**
   ```bash
   claude

   # Then try:
   "Launch a browser and go to google.com"
   ```

### Surface Capabilities (21 Tools)

**Browser Control:**
- launch_browser, close_browser

**Navigation:**
- navigate, go_back, go_forward, reload, get_url, get_title

**Interaction:**
- click, type_text, press_key, hover, scroll

**Forms:**
- fill_form, select_option, check_uncheck

**Data:**
- get_content, get_links, get_attribute

**Utilities:**
- screenshot, wait_for, execute_script

### Surface Examples

**Automated testing:**
```
"Launch browser, go to localhost:3000, click login, enter test@example.com and password123"
```

**Web scraping with JavaScript:**
```
"Go to amazon.com, search for 'laptop', execute JavaScript to get all prices"
```

**Take screenshots:**
```
"Navigate to my-website.com and take a full-page screenshot"
```

**Fill complex forms:**
```
"Go to this signup form and fill it with: name=John, email=john@test.com, password=Test123"
```

---

## Key Differences

| Feature | Phone (Web Scraper) | Surface (Playwright) |
|---------|-------------------|---------------------|
| **Browser Window** | No (HTTP only) | Yes (visible!) |
| **JavaScript Support** | No | Yes (execute any JS) |
| **Click/Type** | No | Yes |
| **Scrape HTML** | Yes | Yes |
| **Extract Data** | Yes | Yes |
| **Forms** | POST requests only | Full interaction |
| **Speed** | Very fast | Slower (browser) |
| **Screenshots** | No | Yes |
| **API Calls** | Yes | Yes |
| **Download Files** | Yes | Yes |

## When to Use Which

### Use Phone (Web Scraper) when:
- Simple data extraction
- Reading HTML/text
- API calls
- Speed is important
- Don't need JavaScript execution

### Use Surface (Playwright) when:
- Need to see the browser
- Site requires JavaScript
- Need to click/type
- Testing user interactions
- Taking screenshots
- Complex automation

---

## Usage Patterns

### Pattern 1: Quick Data Extraction (Phone)
```
You: "Get the top 10 posts from reddit.com/r/programming"
Phone scraper: Fetches HTML, extracts titles/links
Result: JSON list in 2 seconds
```

### Pattern 2: Complex Interaction (Surface)
```
You: "Launch browser, login to my-site.com with my credentials, navigate to dashboard"
Playwright: Opens visible browser, types credentials, clicks, navigates
Result: You watch it happen in real-time
```

### Pattern 3: API Integration (Phone)
```
You: "POST this data to my API: {name: 'test', value: 123}"
Phone scraper: Makes HTTP POST request
Result: API response
```

### Pattern 4: Visual Testing (Surface)
```
You: "Go to my website, take screenshots of homepage, about page, and contact page"
Playwright: Navigates and captures screenshots
Result: 3 PNG files
```

---

## Troubleshooting

### Phone Issues

**"Module not found"**
```bash
npm install
```

**"Cannot scrape this site"**
- Some sites block scrapers
- Try adding custom headers: User-Agent, etc.

**"Data not found"**
- Check the CSS selector
- Use browser dev tools to find correct selector

### Surface Issues

**"Browser not installed"**
```bash
npx playwright install chromium
```

**"Element not found"**
- Use wait_for first
- Try text selectors: "text=Button Name"

**"Too slow"**
- Use headless mode: "Launch in headless mode"

---

## Advanced Tips

### Phone Advanced Features

**Custom headers (bypass some blocks):**
```
"Fetch page from example.com with User-Agent: MyBot/1.0"
```

**Extract specific attributes:**
```
"Scrape all href attributes from links on page.com"
```

**Complex selectors:**
```
"Extract text from 'div.container > .post-title' on site.com"
```

### Surface Advanced Features

**Slow motion for debugging:**
```
Already configured! Actions have 100ms delay when visible
```

**Execute custom JavaScript:**
```
"Run this JavaScript on the page: document.querySelectorAll('.price').map(e => e.textContent)"
```

**Chain multiple actions:**
```
"Launch browser, go to site1.com, take screenshot, go to site2.com, take screenshot, close"
```

---

## Quick Reference

### Phone Commands
```
fetch_page - Get HTML
scrape_data - Extract by selector
get_links - All links
scrape_table - Table to JSON
download_file - Save file
post_request - POST to API
```

### Surface Commands
```
launch_browser - Start Chrome/Firefox
navigate - Go to URL
click - Click element
type_text - Type in field
screenshot - Capture image
close_browser - Stop browser
```

---

## What's Next?

### Phone
- Already working! Try it now
- No additional setup needed
- Works independently

### Surface
- Copy files over
- Run installation steps
- Test with simple navigation

### Both Working Together?
- Phone for quick data gathering
- Surface for complex automation
- Use the right tool for each job

---

**You now have TWO independent automation systems!**
- Phone: Fast web scraping, anywhere
- Surface: Full browser control with visualization

🚀 Ready to automate!
