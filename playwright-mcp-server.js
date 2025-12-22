#!/usr/bin/env node

/**
 * Playwright MCP Server
 * Provides comprehensive browser automation capabilities through the Model Context Protocol
 */

import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from "@modelcontextprotocol/sdk/types.js";
import { chromium, firefox, webkit } from "playwright";

// Global browser and page instances
let browser = null;
let context = null;
let page = null;

const server = new Server(
  {
    name: "playwright-automation",
    version: "1.0.0",
  },
  {
    capabilities: {
      tools: {},
    },
  }
);

// List all available Playwright tools
server.setRequestHandler(ListToolsRequestSchema, async () => {
  return {
    tools: [
      {
        name: "launch_browser",
        description: "Launch a browser (Chrome, Firefox, or Safari). Opens in VISIBLE mode so you can watch in real-time!",
        inputSchema: {
          type: "object",
          properties: {
            browser_type: {
              type: "string",
              enum: ["chromium", "firefox", "webkit"],
              description: "Browser to launch (chromium=Chrome, webkit=Safari)",
              default: "chromium",
            },
            headless: {
              type: "boolean",
              description: "Run headless (invisible) or headed (visible). Default: false (visible!)",
              default: false,
            },
          },
        },
      },
      {
        name: "navigate",
        description: "Navigate to a URL",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "The URL to navigate to",
            },
          },
          required: ["url"],
        },
      },
      {
        name: "click",
        description: "Click an element on the page",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector or text to click (e.g., 'button', '#login', 'text=Sign In')",
            },
          },
          required: ["selector"],
        },
      },
      {
        name: "type_text",
        description: "Type text into an input field",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector for the input field",
            },
            text: {
              type: "string",
              description: "Text to type",
            },
          },
          required: ["selector", "text"],
        },
      },
      {
        name: "screenshot",
        description: "Take a screenshot of the current page",
        inputSchema: {
          type: "object",
          properties: {
            path: {
              type: "string",
              description: "Path to save the screenshot (e.g., 'screenshot.png')",
            },
            fullPage: {
              type: "boolean",
              description: "Capture full scrollable page (default: false)",
              default: false,
            },
          },
          required: ["path"],
        },
      },
      {
        name: "get_content",
        description: "Get the HTML content or text from the page",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector to get content from (optional, gets full page if not provided)",
            },
            type: {
              type: "string",
              enum: ["html", "text"],
              description: "Get HTML or just text content",
              default: "text",
            },
          },
        },
      },
      {
        name: "fill_form",
        description: "Fill out a form with multiple fields",
        inputSchema: {
          type: "object",
          properties: {
            fields: {
              type: "object",
              description: "Object mapping selectors to values (e.g., {'#email': 'test@example.com', '#password': 'secret'})",
            },
          },
          required: ["fields"],
        },
      },
      {
        name: "wait_for",
        description: "Wait for an element to appear or a condition to be met",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector to wait for",
            },
            timeout: {
              type: "number",
              description: "Timeout in milliseconds (default: 30000)",
              default: 30000,
            },
          },
          required: ["selector"],
        },
      },
      {
        name: "get_links",
        description: "Get all links from the current page",
        inputSchema: {
          type: "object",
          properties: {
            filter: {
              type: "string",
              description: "Optional text filter to match link text",
            },
          },
        },
      },
      {
        name: "scroll",
        description: "Scroll the page",
        inputSchema: {
          type: "object",
          properties: {
            direction: {
              type: "string",
              enum: ["up", "down", "top", "bottom"],
              description: "Direction to scroll",
            },
            amount: {
              type: "number",
              description: "Pixels to scroll (not needed for 'top' or 'bottom')",
            },
          },
          required: ["direction"],
        },
      },
      {
        name: "execute_script",
        description: "Execute JavaScript on the page",
        inputSchema: {
          type: "object",
          properties: {
            script: {
              type: "string",
              description: "JavaScript code to execute",
            },
          },
          required: ["script"],
        },
      },
      {
        name: "press_key",
        description: "Press a keyboard key",
        inputSchema: {
          type: "object",
          properties: {
            key: {
              type: "string",
              description: "Key to press (e.g., 'Enter', 'Tab', 'Escape', 'ArrowDown')",
            },
          },
          required: ["key"],
        },
      },
      {
        name: "hover",
        description: "Hover over an element",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector of element to hover over",
            },
          },
          required: ["selector"],
        },
      },
      {
        name: "select_option",
        description: "Select an option from a dropdown",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector for the select element",
            },
            value: {
              type: "string",
              description: "Value or label of the option to select",
            },
          },
          required: ["selector", "value"],
        },
      },
      {
        name: "get_attribute",
        description: "Get an attribute value from an element",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector for the element",
            },
            attribute: {
              type: "string",
              description: "Attribute name (e.g., 'href', 'src', 'class')",
            },
          },
          required: ["selector", "attribute"],
        },
      },
      {
        name: "check_uncheck",
        description: "Check or uncheck a checkbox",
        inputSchema: {
          type: "object",
          properties: {
            selector: {
              type: "string",
              description: "CSS selector for the checkbox",
            },
            checked: {
              type: "boolean",
              description: "true to check, false to uncheck",
            },
          },
          required: ["selector", "checked"],
        },
      },
      {
        name: "go_back",
        description: "Go back to the previous page",
        inputSchema: {
          type: "object",
          properties: {},
        },
      },
      {
        name: "go_forward",
        description: "Go forward to the next page",
        inputSchema: {
          type: "object",
          properties: {},
        },
      },
      {
        name: "reload",
        description: "Reload the current page",
        inputSchema: {
          type: "object",
          properties: {},
        },
      },
      {
        name: "get_title",
        description: "Get the page title",
        inputSchema: {
          type: "object",
          properties: {},
        },
      },
      {
        name: "get_url",
        description: "Get the current URL",
        inputSchema: {
          type: "object",
          properties: {},
        },
      },
      {
        name: "close_browser",
        description: "Close the browser",
        inputSchema: {
          type: "object",
          properties: {},
        },
      },
    ],
  };
});

// Handle tool execution
server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;

  try {
    switch (name) {
      case "launch_browser": {
        const browserType = args?.browser_type || "chromium";
        const headless = args?.headless ?? false; // Default to visible!

        // Close existing browser if any
        if (browser) {
          await browser.close();
        }

        // Launch browser
        const browserEngine = browserType === "chromium" ? chromium :
                             browserType === "firefox" ? firefox : webkit;

        browser = await browserEngine.launch({
          headless,
          // Additional options for better visibility
          slowMo: headless ? 0 : 100, // Slow down actions when visible so you can see them
        });

        context = await browser.newContext();
        page = await context.newPage();

        return {
          content: [
            {
              type: "text",
              text: `✅ Browser launched! (${browserType}, ${headless ? 'headless' : 'VISIBLE - watch it in real-time!'})`,
            },
          ],
        };
      }

      case "navigate": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.goto(args.url, { waitUntil: "domcontentloaded" });
        return {
          content: [{ type: "text", text: `✅ Navigated to ${args.url}` }],
        };
      }

      case "click": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.click(args.selector);
        return {
          content: [{ type: "text", text: `✅ Clicked: ${args.selector}` }],
        };
      }

      case "type_text": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.fill(args.selector, args.text);
        return {
          content: [{ type: "text", text: `✅ Typed text into: ${args.selector}` }],
        };
      }

      case "screenshot": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.screenshot({
          path: args.path,
          fullPage: args.fullPage || false
        });
        return {
          content: [{ type: "text", text: `✅ Screenshot saved to: ${args.path}` }],
        };
      }

      case "get_content": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        let content;
        if (args.selector) {
          const element = await page.locator(args.selector);
          content = args.type === "html"
            ? await element.innerHTML()
            : await element.textContent();
        } else {
          content = args.type === "html"
            ? await page.content()
            : await page.textContent("body");
        }
        return {
          content: [{ type: "text", text: content }],
        };
      }

      case "fill_form": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        for (const [selector, value] of Object.entries(args.fields)) {
          await page.fill(selector, value);
        }
        return {
          content: [{ type: "text", text: `✅ Form filled with ${Object.keys(args.fields).length} fields` }],
        };
      }

      case "wait_for": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.waitForSelector(args.selector, { timeout: args.timeout || 30000 });
        return {
          content: [{ type: "text", text: `✅ Element appeared: ${args.selector}` }],
        };
      }

      case "get_links": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        const links = await page.$$eval("a", (anchors, filter) => {
          return anchors
            .map(a => ({ text: a.textContent?.trim(), href: a.href }))
            .filter(link => !filter || link.text?.includes(filter));
        }, args.filter);
        return {
          content: [{ type: "text", text: JSON.stringify(links, null, 2) }],
        };
      }

      case "scroll": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        const scrollMap = {
          up: `window.scrollBy(0, -${args.amount || 500})`,
          down: `window.scrollBy(0, ${args.amount || 500})`,
          top: "window.scrollTo(0, 0)",
          bottom: "window.scrollTo(0, document.body.scrollHeight)",
        };
        await page.evaluate(scrollMap[args.direction]);
        return {
          content: [{ type: "text", text: `✅ Scrolled ${args.direction}` }],
        };
      }

      case "execute_script": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        const result = await page.evaluate(args.script);
        return {
          content: [{ type: "text", text: `Script executed. Result: ${JSON.stringify(result)}` }],
        };
      }

      case "press_key": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.keyboard.press(args.key);
        return {
          content: [{ type: "text", text: `✅ Pressed key: ${args.key}` }],
        };
      }

      case "hover": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.hover(args.selector);
        return {
          content: [{ type: "text", text: `✅ Hovered over: ${args.selector}` }],
        };
      }

      case "select_option": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.selectOption(args.selector, args.value);
        return {
          content: [{ type: "text", text: `✅ Selected option: ${args.value}` }],
        };
      }

      case "get_attribute": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        const value = await page.getAttribute(args.selector, args.attribute);
        return {
          content: [{ type: "text", text: `${args.attribute}: ${value}` }],
        };
      }

      case "check_uncheck": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        if (args.checked) {
          await page.check(args.selector);
        } else {
          await page.uncheck(args.selector);
        }
        return {
          content: [{ type: "text", text: `✅ Checkbox ${args.checked ? 'checked' : 'unchecked'}` }],
        };
      }

      case "go_back": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.goBack();
        return {
          content: [{ type: "text", text: "✅ Went back" }],
        };
      }

      case "go_forward": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.goForward();
        return {
          content: [{ type: "text", text: "✅ Went forward" }],
        };
      }

      case "reload": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        await page.reload();
        return {
          content: [{ type: "text", text: "✅ Page reloaded" }],
        };
      }

      case "get_title": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        const title = await page.title();
        return {
          content: [{ type: "text", text: title }],
        };
      }

      case "get_url": {
        if (!page) throw new Error("Browser not launched. Use launch_browser first.");
        const url = page.url();
        return {
          content: [{ type: "text", text: url }],
        };
      }

      case "close_browser": {
        if (browser) {
          await browser.close();
          browser = null;
          context = null;
          page = null;
        }
        return {
          content: [{ type: "text", text: "✅ Browser closed" }],
        };
      }

      default:
        throw new Error(`Unknown tool: ${name}`);
    }
  } catch (error) {
    return {
      content: [
        {
          type: "text",
          text: `❌ Error: ${error.message}`,
        },
      ],
      isError: true,
    };
  }
});

// Start the server
async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport);

  // Clean up on exit
  process.on("SIGINT", async () => {
    if (browser) {
      await browser.close();
    }
    process.exit(0);
  });
}

main().catch(console.error);
