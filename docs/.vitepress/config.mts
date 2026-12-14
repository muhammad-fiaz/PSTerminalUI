import { defineConfig } from "vitepress";
import llmstxt from "vitepress-plugin-llms";

// Site configuration
export const SITE_URL = "https://muhammad-fiaz.github.io/PSTerminalUI";
export const SITE_NAME = "PSTerminalUI";
export const SITE_TAGLINE = "Build beautiful, interactive terminal applications with PowerShell.";
export const SITE_DESCRIPTION =
  "PSTerminalUI is a modern, modular PowerShell framework for building interactive terminal applications with reusable widgets, responsive layouts, customizable styling, event handling, state management, and efficient terminal rendering.";

// Centralized analytics & integration IDs (single-load configuration)
export const GA_ID = "G-6BVYCRK57P";
export const GTM_ID = "GTM-P4M9T8ZR";
export const ADSENSE_CLIENT_ID = "ca-pub-2040560600290490";
export const CLARITY_ID = "z5vdzih779";

export default defineConfig({
  vite: {
    plugins: [llmstxt()],
  },
  title: SITE_NAME,
  titleTemplate: `:title | ${SITE_NAME}`,
  description: SITE_DESCRIPTION,
  base: "/PSTerminalUI/",
  lang: "en-US",
  lastUpdated: true,
  cleanUrls: false,

  sitemap: {
    hostname: SITE_URL,
    transformItems: (items) => {
      return items.map((item) => ({
        ...item,
        changefreq: "weekly" as const,
        priority: item.url === "" || item.url === "index.html" ? 1.0 : 0.8,
      }));
    },
  },

  head: [
    ["meta", { name: "author", content: "Muhammad Fiaz" }],
    ["meta", { name: "publisher", content: "Muhammad Fiaz" }],
    ["meta", { name: "robots", content: "index, follow" }],
    ["meta", { name: "language", content: "English" }],
    ["meta", { name: "generator", content: "VitePress" }],

    // Open Graph baseline
    ["meta", { property: "og:type", content: "website" }],
    ["meta", { property: "og:site_name", content: SITE_NAME }],
    ["meta", { property: "og:locale", content: "en_US" }],
    ["meta", { property: "og:image", content: `${SITE_URL}/logo.svg` }],

    // Twitter baseline
    ["meta", { name: "twitter:card", content: "summary" }],
    ["meta", { name: "twitter:site", content: "@muhammadfiaz_" }],
    ["meta", { name: "twitter:creator", content: "@muhammadfiaz_" }],

    // Icons & Manifest
    ["link", { rel: "icon", type: "image/svg+xml", href: "/PSTerminalUI/logo.svg" }],
    ["link", { rel: "manifest", href: "/PSTerminalUI/site.webmanifest" }],
    ["meta", { name: "theme-color", content: "#0EA5E9" }],

    // Google Consent Mode defaults + Google Analytics (loaded once globally)
    [
      "script",
      {},
      `window.dataLayer = window.dataLayer || [];
function gtag(){dataLayer.push(arguments);}
gtag('consent', 'default', {
  'ad_storage': 'denied',
  'ad_user_data': 'denied',
  'ad_personalization': 'denied',
  'analytics_storage': 'denied',
  'wait_for_update': 500
});
gtag('js', new Date());
gtag('config', '${GA_ID}');`,
    ],
    [
      "script",
      { async: "", src: `https://www.googletagmanager.com/gtag/js?id=${GA_ID}` },
    ],

    // Google Tag Manager (noscript injected once after <body> via transformHtml)
    ...(GTM_ID
      ? ([
          [
            "script",
            {},
            `(function(w,d,s,l,i){w[l]=w[l]||[];w[l].push({'gtm.start': new Date().getTime(),event:'gtm.js'});var f=d.getElementsByTagName(s)[0], j=d.createElement(s), dl=l!='dataLayer'?'&l='+l:''; j.async=true; j.src='https://www.googletagmanager.com/gtm.js?id='+i+dl; f.parentNode.insertBefore(j,f);})(window,document,'script','dataLayer','${GTM_ID}');`,
          ],
        ] as [string, Record<string, string>, string][])
      : []),

    // Google AdSense (kept separate from page content)
    ...(ADSENSE_CLIENT_ID
      ? ([
          [
            "script",
            {
              async: "",
              src: `https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=${ADSENSE_CLIENT_ID}`,
              crossorigin: "anonymous",
            },
          ],
        ] as [string, Record<string, string>, string][])
      : []),

    // Microsoft Clarity
    ...(CLARITY_ID
      ? ([
          [
            "script",
            {},
            `(function(c,l,a,r,i,t,y){
              c[a]=c[a]||function(){(c[a].q=c[a].q||[]).push(arguments)};
              t=l.createElement(r);t.async=1;t.src="https://www.clarity.ms/tag/"+i;
              y=l.getElementsByTagName(r)[0];y.parentNode.insertBefore(t,y);
            })(window, document, "clarity", "script", "${CLARITY_ID}");`,
          ],
        ] as [string, Record<string, string>, string][])
      : []),
  ],

  transformHtml(html) {
    if (!GTM_ID) return html;
    const noscript = `<noscript><iframe src="https://www.googletagmanager.com/ns.html?id=${GTM_ID}" height="0" width="0" style="display:none;visibility:hidden"></iframe></noscript>`;
    return html.replace(/<body([^>]*)>/, `<body$1>\n    ${noscript}`);
  },

  transformPageData(pageData: any) {
    const pageTitle = pageData.title || SITE_NAME;
    const pageDescription = pageData.description || SITE_DESCRIPTION;
    const cleanPath = pageData.relativePath.replace(/\.md$/, "");
    let canonicalUrl: string;
    if (cleanPath === "index") {
      canonicalUrl = `${SITE_URL}/`;
    } else if (cleanPath.endsWith("/index")) {
      canonicalUrl = `${SITE_URL}/${cleanPath.slice(0, -"index".length)}`;
    } else {
      canonicalUrl = `${SITE_URL}/${cleanPath}.html`;
    }

    pageData.frontmatter.head ??= [];
    pageData.frontmatter.head.push(
      ["link", { rel: "canonical", href: canonicalUrl }],
      ["meta", { property: "og:title", content: `${pageTitle} | ${SITE_NAME}` }],
      ["meta", { property: "og:url", content: canonicalUrl }],
      ["meta", { name: "twitter:title", content: `${pageTitle} | ${SITE_NAME}` }],
      ["meta", { name: "twitter:url", content: canonicalUrl }]
    );

    if (pageData.frontmatter.description) {
      pageData.frontmatter.head.push(
        ["meta", { property: "og:description", content: pageData.frontmatter.description }],
        ["meta", { name: "twitter:description", content: pageData.frontmatter.description }],
        ["meta", { name: "description", content: pageData.frontmatter.description }]
      );
    }

    if (pageData.frontmatter.keywords) {
      const kw = Array.isArray(pageData.frontmatter.keywords)
        ? pageData.frontmatter.keywords.join(", ")
        : String(pageData.frontmatter.keywords);
      pageData.frontmatter.head.push(["meta", { name: "keywords", content: kw }]);
    }

    const isHome = pageData.relativePath === "index.md";
    const lastUpdated = pageData.lastUpdated
      ? new Date(pageData.lastUpdated).toISOString()
      : new Date().toISOString();

    const graph: any[] = [];
    if (isHome) {
      graph.push({
        "@type": "WebSite",
        name: SITE_NAME,
        url: SITE_URL,
        description: SITE_DESCRIPTION,
        author: {
          "@type": "Person",
          name: "Muhammad Fiaz",
          url: "https://github.com/muhammad-fiaz",
        },
      });
    }

    const authorSchema = {
      "@type": "Person",
      name: "Muhammad Fiaz",
      url: "https://muhammadfiaz.com",
      sameAs: [
        "https://github.com/muhammad-fiaz",
        "https://www.linkedin.com/in/muhammad-fiaz-",
        "https://x.com/muhammadfiaz_",
      ],
    };

    const primarySchema: Record<string, any> = {
      "@type": isHome ? "SoftwareApplication" : "TechArticle",
      name: isHome ? SITE_NAME : pageTitle,
      description: pageDescription,
      url: canonicalUrl,
      image: `${SITE_URL}/logo.svg`,
      author: authorSchema,
      publisher: {
        "@type": "Organization",
        name: SITE_NAME,
        url: SITE_URL,
        logo: {
          "@type": "ImageObject",
          url: `${SITE_URL}/logo.svg`,
        },
      },
    };

    if (isHome) {
      Object.assign(primarySchema, {
        applicationCategory: "DeveloperApplication",
        operatingSystem: "Windows, Linux, macOS",
        programmingLanguage: "PowerShell",
        offers: {
          "@type": "Offer",
          price: "0",
          priceCurrency: "USD",
        },
        downloadUrl: "https://github.com/muhammad-fiaz/PSTerminalUI",
        softwareVersion: "0.1.0",
        license: "https://opensource.org/licenses/MIT",
      });
    } else {
      const pathParts = pageData.relativePath.split("/");
      const section =
        pathParts.length > 1
          ? pathParts[0].charAt(0).toUpperCase() + pathParts[0].slice(1)
          : "Documentation";

      Object.assign(primarySchema, {
        headline: pageTitle,
        articleSection: section,
        mainEntityOfPage: {
          "@type": "WebPage",
          "@id": canonicalUrl,
        },
        datePublished: "2026-12-14T00:00:00Z",
        dateModified: lastUpdated,
      });
    }
    graph.push(primarySchema);

    const breadcrumbs: Record<string, unknown>[] = [
      { "@type": "ListItem", position: 1, name: "Home", item: `${SITE_URL}/` },
    ];
    if (!isHome) {
      breadcrumbs.push({
        "@type": "ListItem",
        position: 2,
        name: pageTitle,
        item: canonicalUrl,
      });
    }
    graph.push({ "@type": "BreadcrumbList", itemListElement: breadcrumbs });

    pageData.frontmatter.head.push([
      "script",
      { type: "application/ld+json" },
      JSON.stringify({
        "@context": "https://schema.org",
        "@graph": graph,
      }),
    ]);
  },

  themeConfig: {
    logo: "/logo.svg",
    siteTitle: SITE_NAME,

    nav: [
      { text: "Home", link: "/" },
      { text: "Guide", link: "/guide/introduction" },
      { text: "Widgets", link: "/widgets/" },
      { text: "API", link: "/api/" },
      { text: "Examples", link: "/examples/" },
      {
        text: "Project",
        items: [
          { text: "Contributing", link: "/guide/contributing" },
          { text: "License (MIT)", link: "/guide/license" },
          { text: "GitHub Repository", link: "https://github.com/muhammad-fiaz/PSTerminalUI" },
          { text: "Sponsor on GitHub", link: "https://github.com/sponsors/muhammad-fiaz" },
        ],
      },
    ],

    sidebar: {
      "/guide/": [
        {
          text: "Getting Started",
          items: [
            { text: "Introduction", link: "/guide/introduction" },
            { text: "Installation", link: "/guide/installation" },
            { text: "Quick Start", link: "/guide/quick-start" },
            { text: "Getting Started", link: "/guide/getting-started" },
          ],
        },
        {
          text: "Core Architecture",
          items: [
            { text: "Architecture Overview", link: "/guide/architecture" },
            { text: "Application Lifecycle", link: "/guide/application-lifecycle" },
            { text: "Rendering Engine", link: "/guide/rendering" },
            { text: "Terminal Backends", link: "/guide/terminal-backends" },
            { text: "Buffers and Frames", link: "/guide/buffers-and-frames" },
            { text: "State Management", link: "/guide/state-management" },
          ],
        },
        {
          text: "Layouts & Visual Design",
          items: [
            { text: "Layouts & Constraints", link: "/guide/layouts" },
            { text: "Responsive Layouts", link: "/guide/responsive-layouts" },
            { text: "Styling & Colors", link: "/guide/styling" },
            { text: "Themes", link: "/guide/themes" },
            { text: "Unicode & Text Processing", link: "/guide/unicode" },
          ],
        },
        {
          text: "Interaction & Events",
          items: [
            { text: "Input Handling", link: "/guide/input" },
            { text: "Keyboard Events & KeyMap", link: "/guide/keyboard" },
            { text: "Mouse Events", link: "/guide/mouse" },
            { text: "Focus Management", link: "/guide/focus" },
          ],
        },
        {
          text: "Operations & Quality",
          items: [
            { text: "Cross-Platform Support", link: "/guide/cross-platform" },
            { text: "Error Handling & Cleanup", link: "/guide/error-handling" },
            { text: "Performance & Benchmarks", link: "/guide/performance" },
            { text: "Testing with TestBackend", link: "/guide/testing" },
            { text: "Troubleshooting", link: "/guide/troubleshooting" },
            { text: "Contributing", link: "/guide/contributing" },
            { text: "MIT License", link: "/guide/license" },
          ],
        },
      ],
      "/widgets/": [
        {
          text: "Widget Catalog",
          items: [
            { text: "Widgets Overview", link: "/widgets/" },
            { text: "Basic Widgets", link: "/widgets/basic" },
            { text: "Layout Widgets", link: "/widgets/layout" },
            { text: "Interactive Widgets", link: "/widgets/interactive" },
            { text: "Display & Chart Widgets", link: "/widgets/display" },
            { text: "Overlay Widgets", link: "/widgets/overlay" },
            { text: "Navigation & Scroll", link: "/widgets/navigation" },
          ],
        },
      ],
      "/api/": [
        {
          text: "Public API Reference",
          items: [
            { text: "API Overview", link: "/api/" },
            { text: "Application & Capabilities", link: "/api/application" },
            { text: "Styling & Themes", link: "/api/styling" },
            { text: "Layout & Geometry", link: "/api/layout" },
            { text: "Text & Unicode", link: "/api/text" },
            { text: "Widget Constructors", link: "/api/widgets" },
            { text: "Testing & Buffers", link: "/api/testing" },
            { text: "Public Types & Enums", link: "/api/types" },
          ],
        },
      ],
      "/examples/": [
        {
          text: "Tutorials & Applications",
          items: [
            { text: "Getting Started Recipes", link: "/examples/" },
            { text: "System & Process Monitors", link: "/examples/applications" },
            { text: "Interactive Task Manager", link: "/examples/task-manager" },
            { text: "Interactive File Browser", link: "/examples/file-browser" },
            { text: "Grid Calculator App", link: "/examples/calculator" },
            { text: "Tabbed Developer Dashboard", link: "/examples/developer-dashboard" },
          ],
        },
      ],
    },

    socialLinks: [
      { icon: "github", link: "https://github.com/muhammad-fiaz/PSTerminalUI" },
    ],

    footer: {
      message: "Released under the MIT License.",
      copyright: "Copyright (c) 2026 Muhammad Fiaz",
    },

    search: {
      provider: "local",
    },

    editLink: {
      pattern: "https://github.com/muhammad-fiaz/PSTerminalUI/edit/main/docs/:path",
      text: "Edit this page on GitHub",
    },

    lastUpdated: {
      text: "Last updated",
      formatOptions: {
        dateStyle: "medium",
        timeStyle: "short",
      },
    },
  },
});
