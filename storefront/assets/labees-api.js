/**
 * Labees API integration for authentication, commerce data, and admin-managed
 * storefront media/curation. Static HTML remains as the failure-safe fallback.
 */
(function () {
  "use strict";

  // Prevent the checked-in editorial fallback cards from flashing while the
  // live catalogue is being requested.
  document.documentElement.classList.add("labees-api-loading");

  // ponytail: single const, swap when backend moves to Firebase/GCP
  const API =
    "https://labees-api-ckrrjnwmfq-ww.a.run.app/api/v1";
  const API_ORIGIN = API.replace(/\/api\/v1\/?$/, "");
  // The checked-in editorial catalog is only a resilient fallback. While the
  // catalog is in showcase mode the API returns the temporary demo products;
  // as soon as a genuine vendor product exists, the API returns only genuine
  // products and these same sections switch over automatically.
  const PROTECT_APPROVED_EDITORIAL_CATALOG = false;

  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const money = (n) => `QAR ${Math.round(n)}`;
  const absoluteMediaUrl = (value) => {
    const url = String(value || "").trim();
    if (!url) return "";
    if (/^https?:\/\//i.test(url)) return url;
    return `${API_ORIGIN}${url.startsWith("/") ? "" : "/"}${url}`;
  };
  const catalogImages = {
    "Classic Black Abaya": ["abaya-02.webp", "abaya-03.webp"],
    "Embroidered Navy Abaya": ["abaya-01.webp", "abaya-03.webp"],
    "White Cotton Thobe": ["thobe-02.webp", "thobe-01.webp"],
    "Boys Casual T-Shirt": ["boys-01.webp", "boys-05.webp"],
    "Silk Hijab Collection": ["hijab-01.webp", "hijab-03.webp"],
    "Comfort Walk Sneakers": ["sneakers-03.webp", "sneakers-04.webp"],
    "Gold Plated Necklace Set": ["necklace-01.webp", "necklace-02.webp"],
    "Leather Crossbody Bag": ["crossbody-02.webp", "crossbody-03.webp"],
    "Natural Glow Foundation": ["foundation-01.webp", "foundation-05.webp"],
    "Arabic Calligraphy Wall Art": ["jewelry-02.webp", "bracelet-01.webp"],
    "Premium Silk Dress": ["dress-01.webp", "dress-05.webp"],
    "Colorful Kids Backpack": ["kids-03.webp", "kids-05.webp"],
    "Luxury Handbag Collection": ["handbag-01.webp", "handbag-08.webp"],
    "Vibrant Lipstick Collection": ["lipstick-01.webp", "lipstick-06.webp"],
    "sweet shirt": ["menswear-01.webp", "menswear-04.webp"],
    "t shirt": ["men-01.webp", "men-04.webp"],
  };
  const localImages = (name) =>
    (catalogImages[name] || ["women-03.webp", "women-04.webp"]).map(
      (file) => `assets/catalog/${file}`,
    );
  const taxonomy = (name) => {
    const value = name.toLowerCase();
    if (/abaya|dress|hijab/.test(value))
      return { departments: ["women"], categories: ["dresses", "modest-wear"] };
    if (/thobe|shirt/.test(value))
      return { departments: ["men"], categories: ["clothing", "activewear"] };
    if (/boy|kid|backpack/.test(value))
      return { departments: ["kids"], categories: ["clothing"] };
    if (/bag|shoe|sneaker/.test(value))
      return {
        departments: ["accessories", "women"],
        categories: ["bags", "footwear"],
      };
    if (/necklace|jewel/.test(value))
      return { departments: ["jewelry"], categories: ["necklaces"] };
    return { departments: ["accessories"], categories: ["beauty"] };
  };
  const categoryDepartment = (slug) => {
    const value = String(slug || "").toLowerCase();
    if (/^women(?:-|$)/.test(value)) return "women";
    if (/^men(?:-|$)/.test(value)) return "men";
    if (/^kids(?:-|$)/.test(value)) return "kids";
    if (/^acc(?:-|$)|^accessories(?:-|$)/.test(value)) return "accessories";
    if (/^fj(?:-|$)|^(?:fine-)?jewelry(?:-|$)/.test(value)) return "jewelry";
    if (/^fw(?:-|$)|^footwear(?:-|$)/.test(value)) return "footwear";
    if (/^beauty(?:-|$)/.test(value)) return "beauty";
    return "";
  };
  const categoryAliases = (slug) => {
    const value = String(slug || "").toLowerCase();
    if (!value) return [];
    const withoutRoot = value.replace(
      /^(women|men|kids|acc|accessories|fj|fine-jewelry|jewelry|fw|footwear|beauty)-/,
      "",
    );
    const leaf = withoutRoot.split("-").at(-1);
    const displayAlias = leaf === "coords" ? "co-ords" : leaf;
    return [...new Set([value, withoutRoot, leaf, displayAlias].filter(Boolean))];
  };
  const productTaxonomy = (product, name) => {
    const categorySlug = product?.category?.slug;
    if (!categorySlug) return taxonomy(name);
    const department = categoryDepartment(categorySlug);
    return {
      departments: department ? [department] : taxonomy(name).departments,
      categories: categoryAliases(categorySlug),
    };
  };
  const slugify = (value) =>
    String(value || "")
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-|-$/g, "");

  // ── Auth state ──────────────────────────────────────────────────────
  const TOKEN_KEY = "labees-auth-token";
  const USER_KEY = "labees-auth-user";

  function getToken() {
    return localStorage.getItem(TOKEN_KEY);
  }
  function getUser() {
    try {
      return JSON.parse(localStorage.getItem(USER_KEY));
    } catch {
      return null;
    }
  }
  function setAuth(token, user) {
    localStorage.setItem(TOKEN_KEY, token);
    localStorage.setItem(USER_KEY, JSON.stringify(user));
    updateAuthUI();
  }
  function clearAuth() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    updateAuthUI();
  }

  function updateAuthUI() {
    const user = getUser();
    const loginBtn = $(".bt-login");
    if (!loginBtn) return;
    if (user) {
      loginBtn.textContent = user.fullName?.split(" ")[0] || "Account";
      loginBtn.removeAttribute("data-open");
      loginBtn.addEventListener("click", handleLogout, { once: true });
    } else {
      loginBtn.textContent = "Log in";
      loginBtn.setAttribute("data-open", "login");
    }
  }

  function handleLogout(e) {
    e.preventDefault();
    if (confirm("Sign out of Labees?")) {
      clearAuth();
      location.reload();
    }
  }

  // ── API helpers ─────────────────────────────────────────────────────
  async function api(path, opts = {}) {
    const headers = {
      "Content-Type": "application/json",
      "Accept-Language": "en",
      ...(opts.headers || {}),
    };
    const token = getToken();
    if (token) headers["Authorization"] = `Bearer ${token}`;
    const res = await fetch(`${API}${path}`, { ...opts, headers });
    const body = await res.json().catch(() => ({}));
    if (!res.ok) {
      const details = body?.error?.details;
      const message =
        body?.message ||
        body?.error?.message ||
        (Array.isArray(details) ? details[0]?.message : "") ||
        `Request failed (${res.status})`;
      throw new Error(message);
    }
    return body;
  }

  // ── Product card HTML (matches existing bt-product structure) ──────
  function productCardHTML(p) {
    const name =
      typeof p.name === "object"
        ? p.name?.en?.name || p.name?.ar?.name || "Product"
        : p.name || "Product";
    const managedPhotos = [p.imageUrl, ...(p.imagePaths || [])]
      .map(absoluteMediaUrl)
      .filter(Boolean);
    const photos = managedPhotos.length ? [...new Set(managedPhotos)] : localImages(name);
    const img = photos[0];
    const img2 = photos[1] || img;
    const price = p.price ?? p.originalPrice ?? 0;
    const discount = p.discount;
    const originalPrice = p.originalPrice;
    const hasDiscount = discount && discount > 0 && price < originalPrice;

    // Variant swatches
    let swatchesHTML = "";
    if (p.variants?.length) {
      const colors = [
        ...new Set(p.variants.filter((v) => v.colorHex).map((v) => v.colorHex)),
      ];
      if (colors.length) {
        swatchesHTML = `<div class="bt-swatches">${colors
          .slice(0, 4)
          .map((c) => `<i class="bt-swatch" style="background:${c}"></i>`)
          .join("")}</div>`;
      }
    }

    const tax = productTaxonomy(p, name);
    const brandName =
      typeof p.brand?.name === "object"
        ? p.brand.name?.en?.name || p.brand.name?.ar?.name || "Labees Designer"
        : p.brand?.name || "Labees Designer";
    const brandId = p.brand?.id || "";
    const brandKey = slugify(brandName);
    return `<article class="bt-product" data-product-id="${p.id}" data-original-price="${originalPrice || price}" data-discount="${discount || 0}" data-variant-index="0" data-departments="${tax.departments.join(",")}" data-categories="${tax.categories.join(",")}" data-brand-name="${brandName}" data-brand-id="${brandId}" data-brand-key="${brandKey}">
      <div class="bt-product__media">
        <img class="bt-main" src="${img}" alt="${name}" loading="lazy">
        <img class="bt-hover" src="${img2}" alt="${name}" loading="lazy">
        <div class="bt-product__actions">
          <button class="bt-round" aria-label="Favorite">♡</button>
          <button class="bt-round" aria-label="Quick view">◉</button>
        </div>
        <button class="bt-product__choose">Select options</button>
      </div>
      <div class="bt-product__info">
        <p class="bt-product__brand" role="link" tabindex="0">${brandName}</p><h3 class="bt-product__name">${name}</h3>
        <div class="bt-price">${hasDiscount ? `<s style="color:#999;font-weight:400">${money(originalPrice)}</s> ` : ""}${money(price)}</div>
        ${swatchesHTML}
      </div>
    </article>`;
  }

  // ── Brand card HTML (matches bt-brand-card) ────────────────────────
  function brandCardHTML(b) {
    const name =
      typeof b.name === "object"
        ? b.name?.en?.name || b.name?.ar?.name || "Brand"
        : b.name || "Brand";
    const desc =
      typeof b.description === "object"
        ? b.description?.en?.name || b.description?.en?.description || ""
        : b.description || "";
    const logo = b.logoUrl || b.imageUrl || "";
    const cover = b.coverUrl || b.imageUrl || b.logoUrl || "";
    const cardImage = logo || cover;
    const brandKey = slugify(name) || `brand-${b.id}`;
    const cats = b.categories?.length
      ? typeof b.categories[0] === "object"
        ? b.categories[0].name?.en?.name || ""
        : ""
      : "";

    const initials = name
      .split(/\s+/)
      .map((part) => part[0] || "")
      .join("")
      .slice(0, 2)
      .toUpperCase();
    window._labeesBrandData = window._labeesBrandData || {};
    window._labeesBrandData[brandKey] = {
      dbId: b.id,
      name,
      logo: logo ? absoluteMediaUrl(logo) : "",
      cover: cover ? absoluteMediaUrl(cover) : "assets/boutique/collection-1.webp",
      image: cover ? absoluteMediaUrl(cover) : "assets/boutique/collection-1.webp",
      description: desc || "A Qatar-based Labees designer collection.",
    };
    return `<article class="bt-brand-card bt-reveal is-visible" data-brand="${brandKey}" data-brand-id="${b.id}" role="button" tabindex="0">
      <button class="bt-brand-card__image" type="button">
        <img src="${cardImage ? absoluteMediaUrl(cardImage) : ""}" alt="${name}"><span>${initials}</span>
      </button>
      <div class="bt-brand-card__body">
        <h3>${name}</h3>
        ${desc ? `<p>${desc.length > 80 ? desc.slice(0, 77) + "…" : desc}</p>` : ""}
        ${cats ? `<small>${cats}</small>` : ""}
        <button class="bt-brand-follow" data-follow-brand>Follow</button>
      </div>
    </article>`;
  }

  // ── Wire product card interactivity (favorites, quick view) ────────
  function wireProductCards(container) {
    $$(`.bt-product`, container).forEach((card) => {
      const actions = $$(".bt-product__actions button", card);
      const getProduct = () => {
        const priceText = $(".bt-price", card)?.textContent || "QAR 0";
        return {
          id:
            card.dataset.productId ||
            ($(".bt-product__name", card)?.textContent || "")
              .toLowerCase()
              .replace(/[^a-z0-9]+/g, "-"),
          name: $(".bt-product__name", card)?.textContent || "",
          price: Number(
            (priceText.match(/[\d,.]+/g) || ["0"]).pop().replace(",", ""),
          ),
          image: $(".bt-main", card)?.getAttribute("src") || "",
          qty: 1,
        };
      };
      // Heart
      actions[0]?.addEventListener("click", (e) => {
        e.preventDefault();
        window._labeesToggleFavorite?.(getProduct());
      });
      // Quick view
      actions[1]?.addEventListener("click", (e) => {
        e.preventDefault();
        window._labeesOpenQuick?.(getProduct());
      });
      // "Select options" button
      $(".bt-product__choose", card)?.addEventListener("click", () =>
        window._labeesOpenQuick?.(getProduct()),
      );
    });
  }

  // ── Load real products into a carousel ─────────────────────────────
  async function loadProducts(
    sectionSelector,
    endpoint,
    { preserveEditorial = true } = {},
  ) {
    if (PROTECT_APPROVED_EDITORIAL_CATALOG && preserveEditorial) return;
    try {
      const res = await api(endpoint);
      const products = res?.data?.products;
      if (!products?.length) return;

      const section = $(sectionSelector);
      if (!section) return;

      const track = $(".bt-products-track", section);
      if (!track) return;

      window._labeesCatalogData = window._labeesCatalogData || {};
      products.forEach((product) => {
        const name =
          typeof product.name === "object"
            ? product.name?.en?.name || product.name?.ar?.name || "Product"
            : product.name || "Product";
        const description =
          typeof product.description === "object"
            ? product.description?.en?.description ||
              product.description?.en?.name ||
              product.description?.ar?.description ||
              ""
            : product.description || "";
        const brand =
          typeof product.brand?.name === "object"
            ? product.brand.name?.en?.name ||
              product.brand.name?.ar?.name ||
              "Labees Designer"
            : product.brand?.name || "Labees Designer";
        const tax = productTaxonomy(product, name);
        window._labeesCatalogData[product.id] = {
          name,
          description,
          brand,
          price: Number(product.price ?? product.originalPrice ?? 0),
          originalPrice: Number(product.originalPrice ?? product.price ?? 0),
          discount: Number(product.discount || 0),
          discountType: product.discountType || "percentage",
          variants: product.variants || [],
          madeToOrder: Boolean(product.madeToOrder),
          deliveryTime: product.deliveryTime || "",
          deliveryNotes: product.deliveryNotes || "",
          measurementFields: product.measurementFields || [],
          minOrderQty: product.minOrderQty || 1,
          maxOrderQty: product.maxOrderQty || null,
          departments: tax.departments,
          categories: [product.category?.slug, ...tax.categories].filter(
            Boolean,
          ),
        };
      });

      track.innerHTML = products.map(productCardHTML).join("");
      // boutique-exact.js delegates product interactions from the document,
      // so dynamically loaded cards work without duplicate click handlers.
      document.dispatchEvent(new CustomEvent("labees:catalog-updated"));
    } catch (e) {
      console.warn(
        `[labees-api] Failed to load products for ${sectionSelector}:`,
        e.message,
      );
      // Keep the static fallback HTML
    }
  }

  // ── Load real brands ───────────────────────────────────────────────
  async function loadBrands(featuredBrandIds = []) {
    if (PROTECT_APPROVED_EDITORIAL_CATALOG) return;
    try {
      const res = await api("/brands?localized=true&limit=100");
      const brands = res?.data?.brands || res?.data;
      if (!brands?.length) return;

      const grid = $(".bt-brand-grid");
      if (!grid) return;

      // Until an admin selects a featured row, all live vendor brands are
      // discoverable automatically. Once they do, preserve their chosen order.
      const selectedBrands = featuredBrandIds.length
        ? featuredBrandIds
            .map((id) => brands.find((brand) => String(brand.id) === String(id)))
            .filter(Boolean)
        : [];
      // Old/deleted designer slots can remain in the admin database. Never
      // let those stale IDs hide every live vendor from shoppers.
      const orderedBrands = selectedBrands.length ? selectedBrands : brands;
      grid.innerHTML = orderedBrands.map(brandCardHTML).join("");
      document.dispatchEvent(new CustomEvent("labees:brands-updated"));
    } catch (e) {
      console.warn("[labees-api] Failed to load brands:", e.message);
    }
  }

  // Used by the public brand page to load the complete live catalog for one
  // designer, rather than only the small product sample shown on the homepage.
  window._labeesRenderBrandProducts = async function (brandId) {
    const response = await api(
      `/products?brandId=${encodeURIComponent(brandId)}&page=1&limit=100`,
    );
    const products = response?.data?.products || [];
    rememberProducts(products);
    return products.map(productCardHTML).join("");
  };

  function rememberProducts(products) {
    window._labeesCatalogData = window._labeesCatalogData || {};
    products.forEach((product) => {
      const name =
        typeof product.name === "object"
          ? product.name?.en?.name || product.name?.ar?.name || "Product"
          : product.name || "Product";
      const description =
        typeof product.description === "object"
          ? product.description?.en?.description ||
            product.description?.en?.name ||
            product.description?.ar?.description ||
            ""
          : product.description || "";
      const brand =
        typeof product.brand?.name === "object"
          ? product.brand.name?.en?.name ||
            product.brand.name?.ar?.name ||
            "Labees Designer"
          : product.brand?.name || "Labees Designer";
      const tax = productTaxonomy(product, name);
      window._labeesCatalogData[product.id] = {
        name,
        description,
        brand,
        imagePaths: (product.imagePaths || []).map(absoluteMediaUrl),
        price: Number(product.price ?? product.originalPrice ?? 0),
        originalPrice: Number(product.originalPrice ?? product.price ?? 0),
        discount: Number(product.discount || 0),
        discountType: product.discountType || "percentage",
        variants: product.variants || [],
        madeToOrder: Boolean(product.madeToOrder),
        deliveryTime: product.deliveryTime || "",
        deliveryNotes: product.deliveryNotes || "",
        measurementFields: product.measurementFields || [],
        minOrderQty: product.minOrderQty || 1,
        maxOrderQty: product.maxOrderQty || null,
        departments: tax.departments,
        categories: [product.category?.slug, ...tax.categories].filter(Boolean),
      };
    });
  }

  function productsFromEntries(entries) {
    return (entries || [])
      .filter((entry) => entry?.product)
      .map((entry) => {
        const product = entry.product;
        const override = absoluteMediaUrl(entry.imageUrl);
        const originals = (product.imagePaths || []).map(absoluteMediaUrl);
        return {
          ...product,
          imageUrl: override || absoluteMediaUrl(product.imageUrl),
          imagePaths: [...new Set([override, ...originals].filter(Boolean))],
        };
      });
  }

  function renderProductEntries(sectionSelector, entries, trackSelector) {
    const products = productsFromEntries(entries);
    const section = $(sectionSelector);
    const track = section && $(trackSelector, section);
    if (!products.length || !track) return false;
    rememberProducts(products);
    track.innerHTML = products.map(productCardHTML).join("");
    document.dispatchEvent(new CustomEvent("labees:catalog-updated"));
    return true;
  }

  async function loadCatalogFallbacks(rendered) {
    try {
      const response = await api("/products?page=1&limit=12");
      const products = response?.data?.products || [];
      if (!products.length) return;
      const entries = products.map((product) => ({ product }));
      if (!rendered.hotPicks) {
        renderProductEntries("#hot-picks", entries.slice(0, 8), ".bt-products-track");
      }
      if (!rendered.availableNow) {
        renderProductEntries("#available-now", entries, ".bt-products-track");
      }
      if (!rendered.latestDrops) {
        renderProductEntries("#latest-curation", entries.slice(0, 8), ".bt-products-track");
      }
      if (!rendered.shopTheLook) {
        renderProductEntries(".bt-look", entries.slice(0, 2), ".bt-look__products");
      }
    } catch (error) {
      console.warn("[labees-api] Failed to load catalog fallback:", error.message);
    }
  }

  async function loadCuratedStorefront() {
    try {
      const response = await api("/home-sections");
      const sections = response?.data || {};
      const rendered = {
        hotPicks: renderProductEntries(
          "#hot-picks",
          sections.hotPicks,
          ".bt-products-track",
        ),
        availableNow: renderProductEntries(
        "#available-now",
        sections.availableNow,
        ".bt-products-track",
        ),
        latestDrops: renderProductEntries(
          "#latest-curation",
          sections.latestDrops,
          ".bt-products-track",
        ),
        shopTheLook: renderProductEntries(
          ".bt-look",
          sections.shopTheLook,
          ".bt-look__products",
        ),
      };

      const campaign = sections.curatedCampaign?.[0];
      const campaignImage = $("[data-cms-placement='campaignPrimary']");
      if (campaign?.imageUrl && campaignImage) {
        campaignImage.src = absoluteMediaUrl(campaign.imageUrl);
      }

      const featuredBrandIds = (sections.popularBrands || [])
        .filter((entry) => entry?.brand?.id)
        .map((entry) => entry.brand.id);
      await Promise.all([
        loadBrands(featuredBrandIds),
        loadCatalogFallbacks(rendered),
      ]);
    } catch (error) {
      console.warn("[labees-api] Failed to load curated storefront:", error.message);
      await Promise.all([loadBrands(), loadCatalogFallbacks({})]);
    } finally {
      document.documentElement.classList.remove("labees-api-loading");
    }
  }

  function storefrontCopyTargets(placement, mediaElement) {
    const article = mediaElement.closest("article, button");
    if (placement === "storyPrimary") {
      return {
        title: $(".bt-story__copy h2"),
        subtitle: $(".bt-story__copy .bt-kicker"),
        link: $(".bt-story__copy a"),
      };
    }
    if (placement.startsWith("newArrival")) {
      return {
        title: $("h3", article),
        subtitle: $("small", article),
        link: $("a", article),
      };
    }
    if (placement === "shopTheLook") {
      return {
        title: $(".bt-look__side .bt-heading"),
        subtitle: $(".bt-look__side .bt-kicker"),
      };
    }
    const collectionPlacements = [
      "collectionWomen",
      "collectionMen",
      "collectionKids",
    ];
    if (collectionPlacements.includes(placement)) {
      return {
        title: $$(".bt-showcase__tab")[collectionPlacements.indexOf(placement)],
        subtitle: placement === "collectionWomen" ? $(".bt-showcase > .bt-heading") : null,
      };
    }
    if (placement.startsWith("campaign")) {
      return {
        title: $("strong", article),
        subtitle: $("small", article),
        button: $("em", article),
        link: article,
      };
    }
    if (placement === "dressPrimary") {
      return {
        title: $(".bt-dress__copy h2"),
        subtitle: $(".bt-dress__copy > p:not(.bt-kicker)"),
        link: $(".bt-dress__copy a"),
      };
    }
    if (placement === "lookbookSecondary") {
      return {
        title: $(".bt-hotcard h4"),
        subtitle: $(".bt-hotcard p"),
      };
    }
    if (placement.startsWith("testimonial")) {
      return {
        title: $("blockquote", article),
        subtitle: $("cite", article),
      };
    }
    if (placement.startsWith("journal")) {
      return {
        title: $("h3", article),
        subtitle: $("small", article),
        link: article,
      };
    }
    return {
      title: $(`[data-cms-title="${placement}"]`),
      subtitle: $(`[data-cms-subtitle="${placement}"]`),
      link: $(`[data-cms-link="${placement}"]`),
    };
  }

  function replaceManagedMedia(element, item) {
    const url = absoluteMediaUrl(item.imageUrl);
    if (!url) return element;
    const wantsVideo = item.mediaType === "video";
    const isVideo = element.tagName === "VIDEO";
    let managed = element;

    if (wantsVideo && !isVideo) {
      const video = document.createElement("video");
      video.className = element.className;
      video.dataset.cmsPlacement = item.placement;
      video.autoplay = true;
      video.muted = true;
      video.loop = true;
      video.playsInline = true;
      video.preload = "metadata";
      element.replaceWith(video);
      managed = video;
    } else if (!wantsVideo && isVideo) {
      const image = document.createElement("img");
      image.className = element.className;
      image.dataset.cmsPlacement = item.placement;
      image.alt = item.title || "Labees storefront media";
      element.replaceWith(image);
      managed = image;
    }

    if (managed.tagName === "VIDEO") {
      managed.replaceChildren();
      const source = document.createElement("source");
      source.src = url;
      source.type = url.toLowerCase().includes(".webm")
        ? "video/webm"
        : "video/mp4";
      managed.append(source);
      managed.load();
      managed.play().catch(() => {});
    } else {
      managed.src = url;
    }

    if (item.action?.type && item.action?.entityId) {
      managed.style.cursor = "pointer";
      managed.setAttribute("role", "link");
      managed.tabIndex = 0;
      const openAction = async (event) => {
        event?.preventDefault();
        event?.stopPropagation();
        const { type, entityId } = item.action;
        if (type === "product") {
          window._labeesOpenProductById?.(entityId);
          return;
        }
        if (type === "brand") {
          window._labeesOpenBrandByDbId?.(entityId);
          return;
        }
        if (type === "category") {
          try {
            const response = await api(`/categories/${entityId}?localized=true`);
            const category = response?.data?.category;
            const department = categoryDepartment(category?.slug);
            const label =
              category?.level === 0
                ? "View All"
                : typeof category?.content === "string"
                  ? category.content
                  : categoryAliases(category?.slug).at(-1) || "View All";
            if (department) window._labeesOpenCategory?.(department, label);
          } catch (error) {
            console.warn(
              "[labees-api] Could not open managed category:",
              error.message,
            );
          }
        }
      };
      managed.addEventListener("click", openAction);
      managed.addEventListener("keydown", (event) => {
        if (event.key === "Enter" || event.key === " ") void openAction(event);
      });
    } else if (item.linkUrl) {
      managed.style.cursor = "pointer";
      managed.setAttribute("role", "link");
      managed.tabIndex = 0;
      const openLink = (event) => {
        event?.preventDefault();
        event?.stopPropagation();
        window.location.href = item.linkUrl;
      };
      managed.addEventListener("click", openLink);
      managed.addEventListener("keydown", (event) => {
        if (event.key === "Enter" || event.key === " ") openLink(event);
      });
    }
    managed.closest("[hidden]")?.removeAttribute("hidden");
    return managed;
  }

  function applySaleBanner(item) {
    const section = $("#m-section-promotion-countdown-timer");
    if (!section) return false;
    section.hidden = false;
    section.style.position = "relative";
    section.style.overflow = "hidden";
    const oldVideo = $("[data-cms-sale-video]", section);
    oldVideo?.remove();
    const url = absoluteMediaUrl(item.imageUrl);
    if (item.mediaType === "video") {
      const video = document.createElement("video");
      video.dataset.cmsSaleVideo = "true";
      video.src = url;
      video.autoplay = true;
      video.muted = true;
      video.loop = true;
      video.playsInline = true;
      Object.assign(video.style, {
        position: "absolute",
        inset: "0",
        width: "100%",
        height: "100%",
        objectFit: "cover",
        opacity: "0.24",
      });
      section.prepend(video);
      video.play().catch(() => {});
      section.style.backgroundImage = "none";
    } else if (url) {
      section.style.backgroundImage = `linear-gradient(#ffffffc9,#ffffffc9), url("${url.replaceAll('"', "%22")}")`;
      section.style.backgroundSize = "cover";
      section.style.backgroundPosition = "center";
    }
    const wrapper = $(".m-promotion-countdown-timer__wrapper", section);
    if (wrapper) {
      wrapper.style.position = "relative";
      wrapper.style.zIndex = "1";
    }
    const title = $(".m-richtext__title", section);
    const subtitle = $(".m-richtext__description p", section);
    const button = $(".m-button", section);
    if (title && item.title) title.textContent = item.title;
    if (subtitle && item.subtitle) subtitle.textContent = item.subtitle;
    if (button && item.buttonLabel) button.textContent = item.buttonLabel;
    if (button && item.linkUrl) button.href = item.linkUrl;
    return true;
  }

  async function loadStorefrontMedia() {
    try {
      const response = await api("/banners?surface=storefront");
      const media = Array.isArray(response?.data) ? response.data : [];
      const applied = new Set();
      for (const item of media) {
        if (!item?.placement || applied.has(item.placement)) continue;
        if (item.placement === "saleBanner") {
          if (applySaleBanner(item)) applied.add(item.placement);
          continue;
        }
        const element = $(`[data-cms-placement="${item.placement}"]`);
        if (!element) continue;
        const managedElement = replaceManagedMedia(element, item);
        applied.add(item.placement);

        const targets = storefrontCopyTargets(item.placement, managedElement);
        const title = targets.title;
        const subtitle = targets.subtitle;
        const link = targets.link;
        const button = targets.button || link;
        if (title && item.title) title.textContent = item.title;
        if (subtitle && item.subtitle) subtitle.textContent = item.subtitle;
        if (link && item.linkUrl) link.href = item.linkUrl;
        if (button && item.buttonLabel) button.textContent = item.buttonLabel;
      }
    } catch (error) {
      console.warn("[labees-api] Failed to load storefront media:", error.message);
    }
  }

  // ── Login modal ────────────────────────────────────────────────────
  function setupLoginModal() {
    const loginPanel = $(".bt-login-panel");
    if (!loginPanel) return;

    loginPanel.innerHTML = `
      <div class="bt-auth-tabs" role="tablist">
        <button class="is-active" type="button" data-auth-tab="login">Sign in</button>
        <button type="button" data-auth-tab="signup">Create account</button>
      </div>
      <section data-auth-panel="login">
        <h2>Welcome to Labees</h2>
        <p>Sign in to access your bag, favorites and order history.</p>
        <form id="labees-login-form">
        <input class="bt-form-field" type="email" placeholder="Email address" required aria-label="Email">
        <input class="bt-form-field" type="password" placeholder="Password" required aria-label="Password" style="margin-top:10px">
        <button class="bt-btn" type="submit" style="margin-top:14px;width:100%">Sign in</button>
        </form>
        <p class="bt-auth-switch">New to Labees? <button type="button" data-auth-switch="signup">Create your customer account</button></p>
        <a class="bt-designer-apply" href="https://portal.labees.qa/#/login/create-account" target="_blank" rel="noopener">Are you a designer? Apply to sell on Labees →</a>
        <div class="bt-auth-error" id="labees-login-error" role="alert"></div>
      </section>
      <section data-auth-panel="signup" hidden>
        <h2>Create your account</h2>
        <p>Save favorites, check out securely and follow your Labees orders.</p>
        <form id="labees-signup-form">
          <input class="bt-form-field" name="fullName" type="text" placeholder="Full name" minlength="2" maxlength="100" autocomplete="name" required>
          <input class="bt-form-field" name="email" type="email" placeholder="Email address" autocomplete="email" required>
          <input class="bt-form-field" name="phoneNumber" type="tel" value="+974 " placeholder="Qatar phone (+974 XXXXXXXX)" autocomplete="tel" required>
          <input class="bt-form-field" name="password" type="password" placeholder="Password (at least 6 characters)" minlength="6" autocomplete="new-password" required>
          <input class="bt-form-field" name="confirmPassword" type="password" placeholder="Confirm password" minlength="6" autocomplete="new-password" required>
          <button class="bt-btn" type="submit">Create account</button>
        </form>
        <p class="bt-auth-switch">Already registered? <button type="button" data-auth-switch="login">Sign in</button></p>
        <a class="bt-designer-apply" href="https://portal.labees.qa/#/login/create-account" target="_blank" rel="noopener">Are you a designer? Apply to sell on Labees →</a>
        <div class="bt-auth-error" id="labees-signup-error" role="alert"></div>
      </section>
    `;

    const showAuthPanel = (name) => {
      $$('[data-auth-panel]', loginPanel).forEach(
        (panel) => (panel.hidden = panel.dataset.authPanel !== name),
      );
      $$('[data-auth-tab]', loginPanel).forEach((tab) =>
        tab.classList.toggle('is-active', tab.dataset.authTab === name),
      );
      loginPanel.closest('.bt-modal')?.scrollTo({ top: 0, behavior: 'smooth' });
    };
    $$('[data-auth-tab]', loginPanel).forEach((tab) =>
      tab.addEventListener('click', () => showAuthPanel(tab.dataset.authTab)),
    );
    $$('[data-auth-switch]', loginPanel).forEach((button) =>
      button.addEventListener('click', () => showAuthPanel(button.dataset.authSwitch)),
    );

    $("#labees-login-form")?.addEventListener("submit", async (e) => {
      e.preventDefault();
      const form = e.target;
      const email = form.querySelector("[type=email]").value.trim();
      const password = form.querySelector("[type=password]").value;
      const errorEl = $("#labees-login-error");
      const btn = form.querySelector(".bt-btn");

      btn.textContent = "Signing in…";
      btn.disabled = true;
      errorEl.textContent = "";

      try {
        const res = await api("/auth/login", {
          method: "POST",
          body: JSON.stringify({ email, password }),
        });
        if (res?.data?.token) {
          setAuth(res.data.token, res.data.user);
          // Close modal
          document.querySelector(".bt-overlay")?.classList.remove("is-open");
          document.querySelector("#bt-login")?.classList.remove("is-open");
          document.documentElement.classList.remove("prevent-scroll");
          window._labeesToast?.(
            `Welcome back, ${res.data.user?.fullName?.split(" ")[0] || ""}!`,
          );
        }
      } catch (err) {
        errorEl.textContent = err.message || "Invalid email or password.";
      } finally {
        btn.textContent = "Sign in";
        btn.disabled = false;
      }
    });

    $("#labees-signup-form")?.addEventListener("submit", async (event) => {
      event.preventDefault();
      const form = event.currentTarget;
      const fields = Object.fromEntries(new FormData(form));
      const errorEl = $("#labees-signup-error");
      const button = $("button[type=submit]", form);
      const phoneNumber = String(fields.phoneNumber).replace(/[\s()-]/g, "");
      errorEl.textContent = "";
      if (!/^\+974\d{8}$/.test(phoneNumber)) {
        errorEl.textContent = "Use a Qatar phone number in +974XXXXXXXX format.";
        return;
      }
      if (fields.password !== fields.confirmPassword) {
        errorEl.textContent = "Passwords do not match.";
        return;
      }
      button.disabled = true;
      button.textContent = "Creating account…";
      try {
        const response = await api("/auth/register", {
          method: "POST",
          body: JSON.stringify({
            fullName: String(fields.fullName).trim(),
            email: String(fields.email).trim().toLowerCase(),
            phoneNumber,
            password: String(fields.password),
            confirmPassword: String(fields.confirmPassword),
          }),
        });
        if (!response?.data?.token) throw new Error("Account was created but sign-in failed.");
        setAuth(response.data.token, response.data.user);
        document.querySelector(".bt-overlay")?.classList.remove("is-open");
        document.querySelector("#bt-login")?.classList.remove("is-open");
        document.documentElement.classList.remove("prevent-scroll");
        window._labeesToast?.("Your Labees account is ready");
      } catch (error) {
        errorEl.textContent = error.message || "Could not create your account.";
      } finally {
        button.disabled = false;
        button.textContent = "Create account";
      }
    });
  }

  // ── Init ────────────────────────────────────────────────────────────
  document.addEventListener("DOMContentLoaded", () => {
    // Expose hooks for boutique-exact.js to call
    window._labeesToast =
      window._labeesToast ||
      ((msg) => {
        const el = $(".bt-toast");
        if (el) {
          el.textContent = msg;
          el.classList.add("is-open");
          clearTimeout(window._labeesToast.t);
          window._labeesToast.t = setTimeout(
            () => el.classList.remove("is-open"),
            2300,
          );
        }
      });

    // Admin-managed content replaces only the matching sections. The checked-in
    // editorial HTML remains visible if an API request or CMS section is empty.
    loadStorefrontMedia();
    loadCuratedStorefront();
    setupLoginModal();
    updateAuthUI();
  });
})();
