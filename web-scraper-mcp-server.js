#!/usr/bin/env node

/**
 * Web Scraper MCP Server (Phone-Compatible)
 * Lightweight web scraping without browser - works on Android/Termux!
 */

import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from "@modelcontextprotocol/sdk/types.js";
import * as cheerio from "cheerio";
import fetch from "node-fetch";

const server = new Server(
  {
    name: "web-scraper",
    version: "1.0.0",
  },
  {
    capabilities: {
      tools: {},
    },
  }
);

// List all available tools
server.setRequestHandler(ListToolsRequestSchema, async () => {
  return {
    tools: [
      {
        name: "fetch_page",
        description: "Fetch HTML content from a URL (no browser needed!)",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL to fetch",
            },
            headers: {
              type: "object",
              description: "Optional custom headers (e.g., User-Agent, Authorization)",
            },
          },
          required: ["url"],
        },
      },
      {
        name: "scrape_data",
        description: "Extract specific data from a webpage using CSS selectors",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL to scrape",
            },
            selector: {
              type: "string",
              description: "CSS selector for elements to extract",
            },
            attribute: {
              type: "string",
              description: "Attribute to extract (text, html, href, src, etc.). Default: text",
              default: "text",
            },
          },
          required: ["url", "selector"],
        },
      },
      {
        name: "get_links",
        description: "Extract all links from a webpage",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL to extract links from",
            },
            filter: {
              type: "string",
              description: "Optional text filter for link text",
            },
          },
          required: ["url"],
        },
      },
      {
        name: "scrape_table",
        description: "Extract data from HTML tables",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL containing the table",
            },
            table_selector: {
              type: "string",
              description: "CSS selector for the table (default: first table)",
              default: "table",
            },
          },
          required: ["url"],
        },
      },
      {
        name: "search_text",
        description: "Search for specific text on a webpage",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL to search",
            },
            search_term: {
              type: "string",
              description: "Text to search for",
            },
          },
          required: ["url", "search_term"],
        },
      },
      {
        name: "get_metadata",
        description: "Extract page metadata (title, description, og tags, etc.)",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL to get metadata from",
            },
          },
          required: ["url"],
        },
      },
      {
        name: "download_file",
        description: "Download a file from a URL",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL of the file to download",
            },
            filename: {
              type: "string",
              description: "Local filename to save as",
            },
          },
          required: ["url", "filename"],
        },
      },
      {
        name: "post_request",
        description: "Make a POST request (for forms, APIs, etc.)",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL to POST to",
            },
            data: {
              type: "object",
              description: "Data to send in POST body",
            },
            headers: {
              type: "object",
              description: "Optional custom headers",
            },
          },
          required: ["url", "data"],
        },
      },
      {
        name: "api_request",
        description: "Make a custom HTTP request (GET, POST, PUT, DELETE, etc.)",
        inputSchema: {
          type: "object",
          properties: {
            method: {
              type: "string",
              enum: ["GET", "POST", "PUT", "DELETE", "PATCH"],
              description: "HTTP method",
            },
            url: {
              type: "string",
              description: "URL for the request",
            },
            headers: {
              type: "object",
              description: "Request headers",
            },
            body: {
              type: "object",
              description: "Request body (for POST, PUT, PATCH)",
            },
          },
          required: ["method", "url"],
        },
      },
      {
        name: "scrape_images",
        description: "Extract all image URLs from a webpage",
        inputSchema: {
          type: "object",
          properties: {
            url: {
              type: "string",
              description: "URL to extract images from",
            },
          },
          required: ["url"],
        },
      },
    ],
  };
});

// Helper function to fetch HTML
async function fetchHTML(url, headers = {}) {
  const defaultHeaders = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
    ...headers,
  };

  const response = await fetch(url, { headers: defaultHeaders });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status}: ${response.statusText}`);
  }
  return await response.text();
}

// Handle tool execution
server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;

  try {
    switch (name) {
      case "fetch_page": {
        const html = await fetchHTML(args.url, args.headers);
        return {
          content: [{ type: "text", text: html }],
        };
      }

      case "scrape_data": {
        const html = await fetchHTML(args.url);
        const $ = cheerio.load(html);
        const results = [];

        $(args.selector).each((i, element) => {
          const $el = $(element);
          let value;

          if (args.attribute === "text") {
            value = $el.text().trim();
          } else if (args.attribute === "html") {
            value = $el.html();
          } else {
            value = $el.attr(args.attribute);
          }

          if (value) results.push(value);
        });

        return {
          content: [
            {
              type: "text",
              text: JSON.stringify(results, null, 2),
            },
          ],
        };
      }

      case "get_links": {
        const html = await fetchHTML(args.url);
        const $ = cheerio.load(html);
        const links = [];

        $("a").each((i, element) => {
          const $link = $(element);
          const text = $link.text().trim();
          const href = $link.attr("href");

          if (href && (!args.filter || text.includes(args.filter))) {
            links.push({ text, href });
          }
        });

        return {
          content: [{ type: "text", text: JSON.stringify(links, null, 2) }],
        };
      }

      case "scrape_table": {
        const html = await fetchHTML(args.url);
        const $ = cheerio.load(html);
        const table = [];

        const $table = $(args.table_selector || "table").first();

        // Get headers
        const headers = [];
        $table.find("thead tr th, tr:first-child th, tr:first-child td").each((i, el) => {
          headers.push($(el).text().trim());
        });

        // Get rows
        $table.find("tbody tr, tr").slice(headers.length > 0 ? 1 : 0).each((i, row) => {
          const rowData = {};
          $(row).find("td, th").each((j, cell) => {
            const header = headers[j] || `column_${j}`;
            rowData[header] = $(cell).text().trim();
          });
          if (Object.keys(rowData).length > 0) {
            table.push(rowData);
          }
        });

        return {
          content: [{ type: "text", text: JSON.stringify(table, null, 2) }],
        };
      }

      case "search_text": {
        const html = await fetchHTML(args.url);
        const $ = cheerio.load(html);
        const bodyText = $("body").text();
        const found = bodyText.includes(args.search_term);

        // Find context around the search term
        const context = [];
        if (found) {
          const index = bodyText.indexOf(args.search_term);
          const start = Math.max(0, index - 100);
          const end = Math.min(bodyText.length, index + args.search_term.length + 100);
          context.push(bodyText.substring(start, end).trim());
        }

        return {
          content: [
            {
              type: "text",
              text: JSON.stringify({ found, context }, null, 2),
            },
          ],
        };
      }

      case "get_metadata": {
        const html = await fetchHTML(args.url);
        const $ = cheerio.load(html);

        const metadata = {
          title: $("title").text(),
          description: $('meta[name="description"]').attr("content"),
          keywords: $('meta[name="keywords"]').attr("content"),
          ogTitle: $('meta[property="og:title"]').attr("content"),
          ogDescription: $('meta[property="og:description"]').attr("content"),
          ogImage: $('meta[property="og:image"]').attr("content"),
          ogUrl: $('meta[property="og:url"]').attr("content"),
          canonical: $('link[rel="canonical"]').attr("href"),
        };

        return {
          content: [{ type: "text", text: JSON.stringify(metadata, null, 2) }],
        };
      }

      case "download_file": {
        const response = await fetch(args.url);
        if (!response.ok) {
          throw new Error(`HTTP ${response.status}: ${response.statusText}`);
        }

        const buffer = await response.arrayBuffer();
        const fs = await import("fs/promises");
        await fs.writeFile(args.filename, Buffer.from(buffer));

        return {
          content: [
            { type: "text", text: `✅ Downloaded to: ${args.filename}` },
          ],
        };
      }

      case "post_request": {
        const response = await fetch(args.url, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            ...args.headers,
          },
          body: JSON.stringify(args.data),
        });

        const result = await response.text();
        return {
          content: [
            {
              type: "text",
              text: `Status: ${response.status}\n\n${result}`,
            },
          ],
        };
      }

      case "api_request": {
        const options = {
          method: args.method,
          headers: args.headers || {},
        };

        if (args.body && ["POST", "PUT", "PATCH"].includes(args.method)) {
          options.headers["Content-Type"] = "application/json";
          options.body = JSON.stringify(args.body);
        }

        const response = await fetch(args.url, options);
        const result = await response.text();

        return {
          content: [
            {
              type: "text",
              text: `Status: ${response.status}\n\n${result}`,
            },
          ],
        };
      }

      case "scrape_images": {
        const html = await fetchHTML(args.url);
        const $ = cheerio.load(html);
        const images = [];

        $("img").each((i, element) => {
          const $img = $(element);
          const src = $img.attr("src");
          const alt = $img.attr("alt");

          if (src) {
            images.push({ src, alt: alt || "" });
          }
        });

        return {
          content: [{ type: "text", text: JSON.stringify(images, null, 2) }],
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
}

main().catch(console.error);
