# Playwright MCP Server - Complete Guide

## What You Just Built

A **complete Playwright browser automation MCP server** with 21 powerful tools that let you control web browsers directly from Claude Code!

## Important: Android/Termux Limitation

**This won't work on Android/Termux** because Playwright needs a full desktop browser.

**Use this on your Surface instead!** Just copy these files to your Surface:
- `playwright-mcp-server.js`
- `package.json`

## Setup on Your Surface (Windows)

### 1. Install Dependencies

```bash
# Navigate to the folder with the files
cd path/to/playwright-mcp-folder

# Install packages
npm install

# Install Chromium browser
npx playwright install chromium

# Optional: Install Firefox and Safari too
npx playwright install firefox webkit
```

### 2. Configure in Claude Code

```bash
# Add the MCP server (adjust path to where you saved the file)
claude mcp add --transport stdio playwright -- node C:\path\to\playwright-mcp-server.js
```

### 3. Start Claude Code

```bash
claude
```

## All 21 Available Tools

### Browser Control
1. **launch_browser** - Start Chrome, Firefox, or Safari (VISIBLE by default!)
2. **close_browser** - Close the browser

### Navigation
3. **navigate** - Go to any URL
4. **go_back** - Go to previous page
5. **go_forward** - Go to next page
6. **reload** - Refresh the page
7. **get_url** - Get current URL
8. **get_title** - Get page title

### Interaction
9. **click** - Click any element
10. **type_text** - Type into input fields
11. **press_key** - Press keyboard keys (Enter, Tab, etc.)
12. **hover** - Hover over elements
13. **scroll** - Scroll up, down, top, bottom

### Forms
14. **fill_form** - Fill multiple form fields at once
15. **select_option** - Select from dropdowns
16. **check_uncheck** - Check/uncheck checkboxes

### Data Extraction
17. **get_content** - Get HTML or text from page
18. **get_links** - Get all links on page
19. **get_attribute** - Get element attributes (href, src, etc.)

### Utilities
20. **screenshot** - Take screenshots (full page or viewport)
21. **wait_for** - Wait for elements to appear
22. **execute_script** - Run custom JavaScript

## Real-World Usage Examples

### Example 1: Search Google

```
You: Launch a browser and search Google for "Playwright tutorial"

Claude will:
1. Launch Chrome (VISIBLE window!)
2. Navigate to google.com
3. Type in search box
4. Click search button
5. You watch it happen in real-time!
```

### Example 2: Scrape Product Prices

```
You: Go to Amazon, search for "laptop", and get me the first 10 product titles and prices

Claude will:
1. Launch browser (visible)
2. Navigate to amazon.com
3. Search for "laptop"
4. Extract product data
5. Return formatted results
```

### Example 3: Fill a Form

```
You: Go to this signup page and fill it out with test data:
     Name: John Doe
     Email: john@example.com
     Password: Test123!

Claude will:
1. Navigate to the form
2. Fill all fields automatically
3. You can watch it type in real-time!
```

### Example 4: Test Your Website

```
You: Go to localhost:3000, click the login button, enter credentials, and check if it works

Claude will:
1. Navigate to your local dev server
2. Click login
3. Fill credentials
4. Report success/failure
5. Take screenshots if errors occur
```

### Example 5: Monitor a Website

```
You: Every 5 minutes, check if mywebsite.com is up and take a screenshot

Claude can:
1. Set up automated monitoring
2. Visit the site
3. Take screenshots
4. Alert you to changes
```

## Key Features

### Real-Time Visibility
- **By default, the browser window is VISIBLE**
- Watch Claude navigate, click, and type in real-time!
- Actions are slightly slowed down (100ms) so you can see what's happening
- Perfect for debugging and demonstrations

### Toggle Headless Mode

```
You: Launch a browser in headless mode

Claude will launch invisibly (faster, uses less resources)
```

### Multi-Browser Support
- **Chromium** (Chrome)
- **Firefox**
- **Webkit** (Safari)

```
You: Launch Firefox instead
```

### Smart Selectors
You can use:
- CSS selectors: `#login`, `.button`, `input[type="email"]`
- Text selectors: `text=Sign In`, `text=Submit`
- Complex selectors: `div.container > button.primary`

### Auto-Waiting
Playwright automatically waits for elements to be ready before interacting with them. No more "element not found" errors!

## Advanced Usage

### Execute Custom JavaScript

```
You: Run JavaScript to get all product prices on this page

Claude can execute:
document.querySelectorAll('.price').map(el => el.textContent)
```

### Full-Page Screenshots

```
You: Take a full-page screenshot of this article

Claude will capture the entire scrollable page
```

### Network Monitoring

```
You: Navigate to the page and tell me what API calls it makes

(Future feature - can be added!)
```

## Tips & Tricks

### 1. Be Specific with Selectors
```
❌ "Click the button"
✅ "Click the button with text 'Sign In'"
✅ "Click #login-button"
```

### 2. Wait for Dynamic Content
```
You: Wait for the results to load, then get all product titles

Claude will use wait_for automatically
```

### 3. Chain Actions
```
You: Launch browser, go to github.com, search for "playwright",
     click the first result, and get the README content

Claude will execute all steps in sequence
```

### 4. Save Data
```
You: Get all the links from this page and save them to links.txt

Claude will extract data and write to file
```

### 5. Batch Operations
```
You: Visit these 5 URLs and take screenshots of each:
     - url1.com
     - url2.com
     ...
```

## Troubleshooting

### "Browser not launched" Error
```
You: Launch a browser first

Claude will start the browser before attempting actions
```

### Element Not Found
```
Try:
1. "Wait for the element to appear first"
2. Use text selectors: "text=Button Name"
3. Inspect the page and get the exact selector
```

### Slow Performance
```
You: Launch in headless mode for faster performance

Headless = invisible = faster
```

## What Makes This Awesome

✅ **21 comprehensive tools** covering all Playwright features
✅ **Real-time visibility** - watch automation happen!
✅ **Multi-browser support** - test across Chrome, Firefox, Safari
✅ **Smart auto-waiting** - no race conditions
✅ **Form automation** - fill complex forms easily
✅ **Data extraction** - scrape any website
✅ **Screenshot capture** - document everything
✅ **Testing automation** - test your web apps
✅ **Custom JavaScript** - unlimited possibilities

## Next Steps

### Try It Out!

```bash
# On your Surface
claude

# Then say:
You: Launch a browser and go to reddit.com

# Watch the magic happen!
```

### Add More Features

Want to add:
- PDF generation?
- Cookie management?
- Multiple tabs?
- Network interception?
- File uploads/downloads?
- Video recording?

Just ask! The MCP server can be extended with any Playwright feature.

## Common Use Cases

1. **Web Scraping** - Extract data from any website
2. **Automated Testing** - Test your web applications
3. **Form Filling** - Auto-fill repetitive forms
4. **Monitoring** - Check website health/changes
5. **Screenshots** - Document web pages
6. **Data Collection** - Gather research data
7. **Social Media** - Automate posts (within ToS!)
8. **E-commerce** - Price monitoring, inventory checks
9. **SEO** - Check rankings, analyze competitors
10. **Quality Assurance** - Regression testing

## Legal & Ethical Use

⚠️ **Always respect:**
- Website Terms of Service
- Robots.txt files
- Rate limits
- Privacy laws (GDPR, etc.)
- Copyright

Use for:
✅ Your own websites
✅ Public data with permission
✅ Testing with authorization
✅ Research within legal bounds

## Questions?

Just ask Claude:
- "How do I click a button that appears after scrolling?"
- "Can you show me how to fill a multi-step form?"
- "How do I extract data from a table?"
- "Can I run this on multiple pages at once?"

---

**Built with Claude Code & Playwright**
Ready to automate the web! 🚀
