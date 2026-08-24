document.addEventListener("DOMContentLoaded", () => {
  const $ = (s, r = document) => r.querySelector(s),
    $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const money = (n) => `QAR ${Math.round(n)}`;
  const read = (key, fallback) => {
    try {
      return JSON.parse(localStorage.getItem(key)) || fallback;
    } catch {
      return fallback;
    }
  };
  const write = (key, value) =>
    localStorage.setItem(key, JSON.stringify(value));
  let cart = read("labees-preview-cart", []),
    favorites = read("labees-preview-favorites", []),
    followedBrands = read("labees-preview-followed-brands", []),
    activeProduct = null;
  const productMeta = {
    "oversize-bomber-jacket": {
      brand: "Noor Modest",
      departments: ["women"],
      categories: ["outerwear"],
      description:
        "A relaxed bomber jacket with a clean oversized shape, selected for effortless everyday layering.",
    },
    "long-sleeve-shirt": {
      brand: "Desert Rose",
      departments: ["women", "men"],
      categories: ["tops"],
      description:
        "A versatile long-sleeve shirt with an easy silhouette and refined finishing.",
    },
    "cotton-trench-coat": {
      brand: "Noor Modest",
      departments: ["women"],
      categories: ["outerwear"],
      description:
        "A lightweight cotton trench designed with a fluid drape and timeless neutral finish.",
    },
    "round-neck-sweater": {
      brand: "Elegant Abayas",
      departments: ["women"],
      categories: ["tops", "knitwear"],
      description:
        "A soft round-neck knit made for comfortable layering across seasons.",
    },
    "ribbed-knit-boat": {
      brand: "Noor Modest",
      departments: ["women"],
      categories: ["tops", "knitwear"],
      description:
        "A fine ribbed knit with a flattering boat neckline and an understated finish.",
    },
    "long-soft-coat": {
      brand: "Desert Rose",
      departments: ["women"],
      categories: ["outerwear"],
      description:
        "A long, softly tailored coat that brings structure to everyday dressing.",
    },
    "wide-leg-tailored": {
      brand: "Noor Modest",
      departments: ["women"],
      categories: ["bottoms"],
      description:
        "Wide-leg tailored trousers with a fluid line and polished drape.",
    },
    "short-fitted": {
      brand: "Desert Rose",
      departments: ["women"],
      categories: ["bottoms", "co-ords"],
      description:
        "A fitted wardrobe piece designed to pair easily with relaxed tailoring.",
    },
    "relaxed-fit-masculine": {
      brand: "Al-Noor Menswear",
      departments: ["men", "women"],
      categories: ["outerwear", "co-ords"],
      description:
        "Relaxed masculine tailoring balanced by a clean, contemporary cut.",
    },
    "platform-sandals": {
      brand: "Najma Collection",
      departments: ["accessories", "women"],
      categories: ["footwear"],
      description:
        "Comfortable platform sandals with a modern profile for day-to-evening wear.",
    },
  };
  const brandMeta = {
    "elegant-abayas": {
      dbId: "69f8e039bfe888dcc83fa7a4",
      name: "Elegant Abayas",
      department: "women",
      image: "assets/boutique/collection-1.webp",
      description:
        "Refined silhouettes and modern detailing for contemporary modest wardrobes.",
    },
    "desert-rose": {
      dbId: "69f8e039bfe888dcc83fa7a6",
      name: "Desert Rose",
      department: "women",
      image: "assets/boutique/dress-1.jpg",
      description:
        "Considered occasionwear and dresses made for memorable evenings.",
    },
    "noor-modest": {
      dbId: "69f8e03bbfe888dcc83fa7b4",
      name: "Noor Modest",
      department: "women",
      image: "assets/boutique/lookbook.webp",
      description: "Easy sets, soft knits and thoughtful everyday staples.",
    },
    "al-noor-menswear": {
      dbId: "69f8e03abfe888dcc83fa7aa",
      name: "Al-Noor Menswear",
      department: "men",
      image: "assets/boutique/collection-9.webp",
      description: "Thobes, relaxed tailoring and modern menswear essentials.",
    },
    "rimal-kids": {
      dbId: "69f8e03abfe888dcc83fa7ae",
      name: "Rimal Kids",
      department: "kids",
      image: "assets/boutique/collection-7.webp",
      description:
        "Comfortable, expressive pieces designed for girls and boys.",
    },
    "najma-collection": {
      dbId: "69f8e039bfe888dcc83fa7a8",
      name: "Najma Collection",
      department: "jewelry",
      image: "assets/boutique/collection-4.webp",
      description:
        "Distinctive jewelry and finishing touches with a statement point of view.",
    },
  };
  const mergeManagedBrands = () => {
    Object.assign(brandMeta, window._labeesBrandData || {});
  };
  mergeManagedBrands();
  document.addEventListener("labees:brands-updated", mergeManagedBrands);
  const cleanProduct = (p) => ({
    id: p.id,
    orderable:
      p.orderable ?? /^[0-9a-f]{24}$/i.test(String(p.id || "")),
    name: p.name,
    price: p.price,
    originalPrice: p.originalPrice || p.price,
    discount: p.discount || 0,
    discountType: p.discountType || "percentage",
    variantIndex: p.variantIndex ?? 0,
    image: p.image,
    images: p.images || [p.image],
    colors: p.colors || [],
    brand: p.brand || "Labees Designer",
    description: p.description || "",
    variants: (p.variants || []).map((variant, index) => ({
      index,
      size: variant.size || variant.volume || "One Size",
      color: variant.color || "As shown",
      colorHex: variant.colorHex || "#171717",
      price: Number(variant.price ?? p.originalPrice ?? p.price ?? 0),
      stock: Number(variant.stock ?? 0),
      imagePaths: variant.imagePaths || [],
    })),
    madeToOrder: Boolean(p.madeToOrder),
    deliveryTime: p.deliveryTime || "",
    deliveryNotes: p.deliveryNotes || "",
    measurementFields: p.measurementFields || [],
    minOrderQty: Number(p.minOrderQty || 1),
    maxOrderQty: p.maxOrderQty ? Number(p.maxOrderQty) : null,
    departments: p.departments || [],
    categories: p.categories || [],
    qty: p.qty || 1,
  });
  cart = cart.map(cleanProduct);
  favorites = favorites.map(cleanProduct);
  const productFrom = (el) => {
    const card = el.closest(".bt-product");
    if (!card) return null;
    const priceText = $(".bt-price", card)?.textContent || "QAR 0";
    const id =
      card.dataset.productId ||
      ($(".bt-product__name", card)?.textContent || "product")
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "-");
    const dataMeta = {
      brand: card.dataset.brandName,
      departments: (card.dataset.departments || "").split(",").filter(Boolean),
      categories: (card.dataset.categories || "").split(",").filter(Boolean),
    };
    const meta = { ...dataMeta, ...(productMeta[id] || {}) };
    const apiProduct = window._labeesCatalogData?.[id] || {};
    const images = [
      ...new Set(
        $$("img", card)
          .map((img) => img.getAttribute("src"))
          .filter(Boolean),
      ),
    ];
    const colors = $$(".bt-swatch", card)
      .map((s) => s.style.background || s.style.backgroundColor)
      .filter(Boolean);
    return cleanProduct({
      id,
      name:
        apiProduct.name ||
        $(".bt-product__name", card)?.textContent ||
        "Labees product",
      price: Number(
        apiProduct.price ??
          (priceText.match(/[\d,.]+/g) || ["0"]).pop().replace(",", ""),
      ),
      originalPrice:
        Number(apiProduct.originalPrice ?? card.dataset.originalPrice ?? 0) ||
        undefined,
      discount: Number(apiProduct.discount ?? card.dataset.discount ?? 0),
      discountType: apiProduct.discountType || "percentage",
      variantIndex: Number(card.dataset.variantIndex || 0),
      image: images[0] || "",
      images,
      colors,
      qty: 1,
      ...apiProduct,
      ...meta,
      description: apiProduct.description || meta.description || "",
      brand: apiProduct.brand || meta.brand,
    });
  };
  const catalog = () => {
    const map = new Map();
    $$(".bt-product").forEach((card) => {
      const p = productFrom(card);
      if (p && !map.has(p.id)) map.set(p.id, p);
    });
    return [...map.values()];
  };
  const productCardHTML = (p) =>
    `<article class="bt-product" data-product-id="${p.id}" data-original-price="${p.originalPrice || p.price}" data-discount="${p.discount || 0}" data-variant-index="${p.variantIndex || 0}"><div class="bt-product__media"><img class="bt-main" src="${p.image}" alt="${p.name}">${p.images?.[1] ? `<img class="bt-hover" src="${p.images[1]}" alt="${p.name} styled">` : ""}<div class="bt-product__actions"><button class="bt-round" aria-label="Favorite">${heartIcon(false)}</button><button class="bt-round" aria-label="View product">${eyeIcon}</button></div><button class="bt-product__choose">Select options</button></div><div class="bt-product__info"><p class="bt-product__brand">${p.brand || "Labees Designer"}</p><h3 class="bt-product__name">${p.name}</h3><div class="bt-price">${p.discount > 0 && p.originalPrice > p.price ? `<s>${money(p.originalPrice)}</s> ` : ""}${money(p.price)}</div>${p.colors?.length ? `<div class="bt-swatches">${p.colors.map((c) => `<i class="bt-swatch" style="background:${c}"></i>`).join("")}</div>` : ""}</div></article>`;
  const toast = (message) => {
    const el = $(".bt-toast");
    el.textContent = message;
    el.classList.add("is-open");
    clearTimeout(toast.timer);
    toast.timer = setTimeout(() => el.classList.remove("is-open"), 2300);
  };
  window._labeesToast = toast;

  const io = new IntersectionObserver(
    (es) =>
      es.forEach((e) => {
        if (e.isIntersecting) {
          e.target.classList.add("is-visible");
          io.unobserve(e.target);
        }
      }),
    { threshold: 0.12 },
  );
  $$(".bt-reveal").forEach((el) => io.observe(el));
  $$("[data-carousel]").forEach((carousel) => {
    const track = $(".bt-products-track", carousel);
    $(".prev", carousel)?.addEventListener("click", () =>
      track.scrollBy({ left: -track.clientWidth * 0.8, behavior: "smooth" }),
    );
    $(".next", carousel)?.addEventListener("click", () =>
      track.scrollBy({ left: track.clientWidth * 0.8, behavior: "smooth" }),
    );
  });

  const heartIcon = (filled) =>
    `<svg viewBox="0 0 24 24" fill="${filled ? "currentColor" : "none"}" stroke="currentColor" stroke-width="1.6"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8Z"/></svg>`;
  const eyeIcon = `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6Z"/><circle cx="12" cy="12" r="2.7"/></svg>`;

  const tabs = $$(".bt-showcase__tab"),
    panels = $$(".bt-showcase__panel");
  const activate = (i) => {
    tabs.forEach((t, n) => t.classList.toggle("active", n === i));
    panels.forEach((p, n) => {
      p.classList.toggle("active", n === i);
      p.tabIndex = n === i ? 0 : -1;
    });
  };
  tabs.forEach((t, i) => {
    t.addEventListener("mouseenter", () => activate(i));
    t.addEventListener("click", () => {
      activate(i);
      openCategory(["women", "men", "kids"][i], "View All");
    });
  });
  panels.forEach((panel) => {
    const department = panel.dataset.collectionDepartment;
    if (!department) return;
    const openPanel = (event) => {
      if (event.target.closest("[data-cms-placement][role='link']")) return;
      openCategory(department, "View All");
    };
    panel.addEventListener("click", openPanel);
    panel.addEventListener("keydown", (event) => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        openPanel(event);
      }
    });
  });
  const lookbookItems = [
    {
      img: "assets/boutique/lookbook-p1.webp",
      name: "Contrast Pinstripe",
      price: "QAR 193",
    },
    {
      img: "assets/boutique/lookbook-p2.webp",
      name: "Oversize Short Sleeve",
      price: "QAR 302",
    },
  ];
  let lookbookIndex = 0;
  const showLookbook = (i) => {
    lookbookIndex = (i + lookbookItems.length) % lookbookItems.length;
    const card = $(".bt-hotcard"),
      data = lookbookItems[lookbookIndex];
    card.classList.add("is-changing");
    setTimeout(() => {
      $("img", card).src = data.img;
      $("img", card).alt = data.name;
      $("h4", card).textContent = data.name;
      $("p", card).textContent = data.price;
      card.classList.remove("is-changing");
    }, 140);
    $$(".bt-hotspot").forEach((b, n) =>
      b.classList.toggle("is-active", n === lookbookIndex),
    );
    $("[data-lookbook-page]").textContent =
      `${lookbookIndex + 1}/${lookbookItems.length}`;
  };
  $$(".bt-hotspot").forEach((b, i) => {
    b.addEventListener("mouseenter", () => showLookbook(i));
    b.addEventListener("focus", () => showLookbook(i));
  });
  $("[data-lookbook-prev]")?.addEventListener("click", () =>
    showLookbook(lookbookIndex - 1),
  );
  $("[data-lookbook-next]")?.addEventListener("click", () =>
    showLookbook(lookbookIndex + 1),
  );
  showLookbook(0);
  $$("video[autoplay]").forEach((v) => v.play().catch(() => {}));

  const overlay = $(".bt-overlay");
  const closeUI = () => {
    $$(".bt-drawer,.bt-modal").forEach((x) => {
      x.classList.remove("is-open");
      if (x.classList.contains("bt-modal"))
        x.setAttribute("aria-hidden", "true");
    });
    overlay.classList.remove("is-open");
    document.documentElement.classList.remove("prevent-scroll");
  };
  const openUI = (id) => {
    closeUI();
    const el = $(`#bt-${id}`);
    if (!el) return;
    el.classList.add("is-open");
    el.setAttribute("aria-hidden", "false");
    overlay.classList.add("is-open");
    document.documentElement.classList.add("prevent-scroll");
    if (id === "cart") renderCart();
    if (id === "favorites") renderFavorites();
    if (id === "support") refreshSupport();
    if (id === "search") {
      renderSearch("");
      setTimeout(() => $(".bt-search-input")?.focus(), 250);
    }
  };
  const hasHistoryView = () => Boolean(history.state?.labeesView);
  const closeView = () => {
    if ($(".bt-drawer.is-open")) return closeUI();
    if (hasHistoryView()) return history.back();
    if (
      $("#bt-quick.is-open") ||
      $("#bt-category.is-open") ||
      location.hash === "#support" ||
      location.hash === "#login"
    ) {
      history.replaceState(
        { labeesView: false, view: "home" },
        "",
        "#home",
      );
    }
    closeUI();
  };
  $$("[data-close-ui]").forEach((el) =>
    el.addEventListener("click", closeView),
  );
  $$("[data-view-back]").forEach((el) =>
    el.addEventListener("click", closeView),
  );
  const mega = $("#bt-mega"),
    menuLinks = $$("[data-menu]");
  let megaTimer;
  const openMega = (name) => {
    clearTimeout(megaTimer);
    $$("[data-menu-panel]", mega).forEach((p) =>
      p.classList.toggle("is-active", p.dataset.menuPanel === name),
    );
    menuLinks.forEach((a) =>
      a.classList.toggle("is-active", a.dataset.menu === name),
    );
    mega.classList.add("is-open");
  };
  const closeMega = () => {
    mega.classList.remove("is-open");
    menuLinks.forEach((a) => a.classList.remove("is-active"));
  };
  const scheduleMegaClose = () => {
    clearTimeout(megaTimer);
    megaTimer = setTimeout(closeMega, 170);
  };
  menuLinks.forEach((el) => {
    el.addEventListener("mouseenter", () => openMega(el.dataset.menu));
    el.addEventListener("focus", () => openMega(el.dataset.menu));
    el.addEventListener("click", (e) => {
      e.preventDefault();
      if (el.matches("a")) {
        closeMega();
        openCategory(el.dataset.menu, "View All");
      } else {
        const same =
          mega.classList.contains("is-open") &&
          $(`[data-menu-panel="${el.dataset.menu}"]`, mega)?.classList.contains(
            "is-active",
          );
        same ? closeMega() : openMega(el.dataset.menu);
      }
    });
    el.addEventListener("mouseleave", scheduleMegaClose);
  });
  mega.addEventListener("mouseenter", () => clearTimeout(megaTimer));
  mega.addEventListener("mouseleave", scheduleMegaClose);
  const previewMenu = new URLSearchParams(location.search).get("menu");
  if (previewMenu && $(`[data-menu-panel="${previewMenu}"]`, mega))
    openMega(previewMenu);
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      closeUI();
      closeMega();
    }
  });
  $$("[data-open]").forEach((el) =>
    el.addEventListener("click", (e) => {
      e.preventDefault();
      openUI(el.dataset.open);
    }),
  );
  $$("[data-open][role=button]").forEach((el) =>
    el.addEventListener("keydown", (event) => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        openUI(el.dataset.open);
      }
    }),
  );
  $$("#bt-mega a").forEach((a) => a.addEventListener("click", closeMega));

  const categoryImages = {
    women: "assets/boutique/collection-1.webp",
    men: "assets/boutique/collection-9.webp",
    kids: "assets/boutique/collection-7.webp",
    accessories: "assets/boutique/collection-8.webp",
    jewelry: "assets/boutique/collection-4.webp",
  };
  const departmentNames = {
    women: "Women",
    men: "Men",
    kids: "Kids",
    accessories: "Accessories",
    jewelry: "Fine Jewelry",
  };
  let activeDepartment = "women",
    activeCategoryItems = [];
  const selectedFilters = {
    category: new Set(),
    brand: new Set(),
    color: new Set(),
    maxPrice: 1000,
  };
  const renderCategoryFilters = () => {
    const categoryHost = $("[data-filter-categories]"),
      brandHost = $("[data-filter-brands]");
    if (categoryHost) {
      const values = [
        ...new Set(activeCategoryItems.flatMap((p) => p.categories)),
      ]
        .filter(Boolean)
        .sort();
      categoryHost.innerHTML = values
        .map(
          (v) =>
            `<label class="bt-filter-option"><input type="checkbox" data-filter-category="${v}">${v.replace(/-/g, " ")}</label>`,
        )
        .join("");
    }
    if (brandHost) {
      const values = [...new Set(activeCategoryItems.map((p) => p.brand))]
        .filter(Boolean)
        .sort();
      brandHost.innerHTML = values
        .map(
          (v) =>
            `<label class="bt-filter-option"><input type="checkbox" data-filter-brand="${v}">${v}</label>`,
        )
        .join("");
    }
  };
  const renderFilteredCategory = () => {
    const query = ($("[data-filter-brand-search]")?.value || "")
      .trim()
      .toLowerCase();
    const items = activeCategoryItems.filter(
      (p) =>
        (!selectedFilters.category.size ||
          p.categories.some((x) => selectedFilters.category.has(x))) &&
        (!selectedFilters.brand.size || selectedFilters.brand.has(p.brand)) &&
        (!query || p.brand.toLowerCase().includes(query)) &&
        p.price <= selectedFilters.maxPrice &&
        (!selectedFilters.color.size ||
          p.colors.some((c) =>
            [...selectedFilters.color].some((chosen) =>
              String(c).toLowerCase().includes(chosen),
            ),
          )),
    );
    $("[data-category-count]").textContent = items.length;
    const hasFilters =
      selectedFilters.category.size ||
      selectedFilters.brand.size ||
      selectedFilters.color.size ||
      query ||
      selectedFilters.maxPrice < 1000;
    const categoryTitle = $("[data-category-title]")?.textContent || "Collection";
    $("[data-category-products]").innerHTML = items.length
      ? items.map(productCardHTML).join("")
      : hasFilters
        ? '<div class="bt-category__empty"><h2>No matching pieces</h2><p>Clear a filter to see more of the collection.</p></div>'
        : `<div class="bt-category__empty"><h2>${categoryTitle} coming soon</h2><p>New pieces from Labees designers are coming soon.</p></div>`;
    $$(".bt-product", $("[data-category-products]")).forEach(
      (card) => (card.style.cursor = "pointer"),
    );
    syncFavoriteButtons();
  };
  const resetFilters = () => {
    selectedFilters.category.clear();
    selectedFilters.brand.clear();
    selectedFilters.color.clear();
    selectedFilters.maxPrice = 1000;
    $$("[data-catalog-filters] input[type=checkbox]").forEach(
      (x) => (x.checked = false),
    );
    $$("[data-filter-colors] button").forEach((x) =>
      x.classList.remove("is-active"),
    );
    if ($("[data-filter-brand-search]"))
      $("[data-filter-brand-search]").value = "";
    if ($("[data-price-max]")) $("[data-price-max]").value = 1000;
    if ($("[data-price-value]"))
      $("[data-price-value]").textContent = "QAR 1,000";
  };
  const setViewHistory = (state, push = true) => {
    if (!push) return;
    history.pushState(
      { labeesView: true, ...state },
      "",
      `#${state.view}/${state.id || state.department || ""}${state.category ? `/${state.category.toLowerCase().replace(/\s+/g, "-")}` : ""}`,
    );
  };
  const openCategory = (
    department = "women",
    category = "View All",
    push = true,
  ) => {
    activeDepartment = department;
    const normalized = category.toLowerCase().replace(/\s+/g, "-");
    const fullCatalog = catalog(),
      liveCatalog = fullCatalog.filter((p) => /^[0-9a-f]{24}$/i.test(p.id));
    const all = liveCatalog.length ? liveCatalog : fullCatalog;
    const departmentItems = all.filter((p) =>
      p.departments.includes(department),
    );
    const exact = departmentItems.filter((p) =>
      p.categories.includes(normalized),
    );
    const items = normalized === "view-all" ? departmentItems : exact;
    const departmentName = departmentNames[department] || department;
    const title =
      normalized === "view-all" ? `Shop ${departmentName}` : category;
    $("[data-category-department]").textContent = departmentName;
    $("[data-category-department]").hidden = false;
    $("[data-category-title]").textContent = title;
    $("[data-category-description]").textContent = items.length
      ? `Explore ${normalized === "view-all" ? "the latest pieces" : category.toLowerCase()} curated from Labees designers in Qatar.`
      : `New ${category.toLowerCase()} pieces from Labees designers are coming soon.`;
    $("[data-category-image]").src =
      categoryImages[department] || categoryImages.women;
    $("[data-category-image]").alt = `${departmentName} collection`;
    $("[data-category-follow]").hidden = true;
    activeCategoryItems = items;
    resetFilters();
    renderCategoryFilters();
    renderFilteredCategory();
    $("[data-category-all]").hidden = normalized === "view-all";
    openUI("category");
    $("#bt-category").scrollTop = 0;
    setViewHistory({ view: "category", department, category }, push);
  };
  $$('#bt-mega a[href="#collections"]').forEach((a) =>
    a.addEventListener("click", (e) => {
      e.preventDefault();
      e.stopPropagation();
      const department =
        a.closest("[data-menu-panel]")?.dataset.menuPanel || "women";
      openCategory(
        department,
        a.classList.contains("bt-mega__visual")
          ? "View All"
          : a.textContent.trim(),
      );
    }),
  );
  $$('footer a[href="#collections"]').forEach((a) =>
    a.addEventListener("click", (e) => {
      e.preventDefault();
      openCategory(
        {
          women: "women",
          men: "men",
          kids: "kids",
          accessories: "accessories",
          "fine jewelry": "jewelry",
        }[a.textContent.trim().toLowerCase()] || "women",
        "View All",
      );
    }),
  );
  $("[data-category-all]")?.addEventListener("click", () =>
    openCategory(activeDepartment, "View All"),
  );
  $("[data-catalog-filters]")?.addEventListener("change", (e) => {
    if (e.target.matches("[data-filter-category]")) {
      e.target.checked
        ? selectedFilters.category.add(e.target.dataset.filterCategory)
        : selectedFilters.category.delete(e.target.dataset.filterCategory);
    }
    if (e.target.matches("[data-filter-brand]")) {
      e.target.checked
        ? selectedFilters.brand.add(e.target.dataset.filterBrand)
        : selectedFilters.brand.delete(e.target.dataset.filterBrand);
    }
    renderFilteredCategory();
  });
  $("[data-filter-colors]")?.addEventListener("click", (e) => {
    const button = e.target.closest("[data-color]");
    if (!button) return;
    button.classList.toggle("is-active");
    button.classList.contains("is-active")
      ? selectedFilters.color.add(button.dataset.color)
      : selectedFilters.color.delete(button.dataset.color);
    renderFilteredCategory();
  });
  $("[data-filter-brand-search]")?.addEventListener(
    "input",
    renderFilteredCategory,
  );
  $("[data-price-max]")?.addEventListener("input", (e) => {
    selectedFilters.maxPrice = Number(e.target.value);
    $("[data-price-value]").textContent = money(selectedFilters.maxPrice);
    renderFilteredCategory();
  });
  $("[data-filter-clear]")?.addEventListener("click", () => {
    resetFilters();
    renderFilteredCategory();
  });
  $("[data-mobile-filter]")?.addEventListener("click", () =>
    $("[data-catalog-filters]")?.classList.toggle("is-open"),
  );
  $$("[data-campaign]").forEach((button) =>
    button.addEventListener("click", () => {
      const all = catalog(),
        live = all.filter((p) => /^[0-9a-f]{24}$/i.test(p.id)),
        source = live.length ? live : all;
      activeCategoryItems =
        button.dataset.campaign === "sale"
          ? source.filter((p) => p.discount > 0 && p.originalPrice > p.price)
          : source.slice(0, 10);
      activeDepartment = "women";
      $("[data-category-department]").textContent =
        button.dataset.campaign === "sale"
          ? "SPECIAL OFFERS"
          : "THE LABEES EDIT";
      $("[data-category-title]").textContent =
        button.dataset.campaign === "sale" ? "On Sale" : "Curated by Labees";
      $("[data-category-description]").textContent =
        button.dataset.campaign === "sale"
          ? "Discover current offers from Labees designers."
          : "A considered selection of standout pieces chosen by Labees.";
      $("[data-category-image]").src = button.querySelector("img").src;
      $("[data-category-follow]").hidden = true;
      $("[data-category-all]").hidden = true;
      resetFilters();
      renderCategoryFilters();
      renderFilteredCategory();
      openUI("category");
      $("#bt-category").scrollTop = 0;
      setViewHistory(
        {
          view: "category",
          department: "women",
          category: button.dataset.campaign === "sale" ? "On Sale" : "Curated",
        },
        true,
      );
    }),
  );

  const syncBrandButtons = () => {
    $$("[data-brand]").forEach((card) => {
      const id = card.dataset.brand;
      const button = $("[data-follow-brand]", card);
      if (!button) return;
      const following = followedBrands.includes(id);
      button.textContent = following ? "Following" : "Follow";
      button.classList.toggle("is-following", following);
      button.setAttribute("aria-pressed", following);
    });
    const profileButton = $("[data-category-follow]");
    if (profileButton?.dataset.brandId) {
      const following = followedBrands.includes(profileButton.dataset.brandId);
      profileButton.textContent = following ? "Following" : "Follow";
      profileButton.classList.toggle("is-following", following);
      profileButton.setAttribute("aria-pressed", following);
    }
  };
  const toggleBrand = async (id) => {
    const token = localStorage.getItem("labees-auth-token");
    if (!token) {
      toast("Sign in to follow Labees designers");
      openUI("login");
      return;
    }
    const brand = brandMeta[id];
    if (!brand?.dbId) {
      toast("This designer will be available to follow soon");
      return;
    }
    const wasFollowing = followedBrands.includes(id);
    try {
      const response = await fetch(
        `https://labees-api-ckrrjnwmfq-ww.a.run.app/api/v1/users/follows/brands/${brand.dbId}`,
        {
          method: wasFollowing ? "DELETE" : "POST",
          headers: {
            Authorization: `Bearer ${token}`,
            "Accept-Language": "en",
          },
        },
      );
      if (response.status === 401) {
        localStorage.removeItem("labees-auth-token");
        localStorage.removeItem("labees-auth-user");
        throw new Error("Your session expired. Please sign in again.");
      }
      if (!response.ok)
        throw new Error("Could not update this follow right now.");
      followedBrands = wasFollowing
        ? followedBrands.filter((value) => value !== id)
        : [...followedBrands, id];
      write("labees-preview-followed-brands", followedBrands);
      syncBrandButtons();
      toast(wasFollowing ? "Brand unfollowed" : "Brand followed");
    } catch (error) {
      toast(error.message || "Could not update this follow right now.");
    }
  };
  const openBrand = (id, push = true) => {
    mergeManagedBrands();
    const brand = brandMeta[id];
    if (!brand) return;
    const items = catalog().filter((p) => p.brand === brand.name);
    activeDepartment = brand.department || items[0]?.departments?.[0] || "women";
    const follow = $("[data-category-follow]");
    $("[data-category-department]").textContent = "Designer";
    $("[data-category-department]").hidden = true;
    $("[data-category-title]").textContent = brand.name;
    $("[data-category-description]").textContent = brand.description;
    $("[data-category-image]").src = brand.cover || brand.image;
    $("[data-category-image]").alt = brand.name;
    const brandLogo = $("[data-category-logo]");
    if (brand.logo) {
      brandLogo.src = brand.logo;
      brandLogo.alt = `${brand.name} logo`;
      brandLogo.hidden = false;
    } else {
      brandLogo.removeAttribute("src");
      brandLogo.alt = "";
      brandLogo.hidden = true;
    }
    $("[data-category-count]").textContent = items.length;
    const productHost = $("[data-category-products]");
    productHost.innerHTML = items.length
      ? items.map(productCardHTML).join("")
      : '<div class="bt-category__empty"><h2>New collection coming soon</h2><p>Follow this designer to see their first drop.</p></div>';
    $("[data-category-all]").hidden = true;
    follow.hidden = false;
    follow.dataset.brandId = id;
    follow.textContent = followedBrands.includes(id) ? "Following" : "Follow";
    follow.classList.toggle("is-following", followedBrands.includes(id));
    openUI("category");
    $("#bt-category").scrollTop = 0;
    syncFavoriteButtons();
    setViewHistory({ view: "brand", id }, push);

    // Replace the homepage sample with every live product belonging to this
    // brand as soon as the API returns it.
    if (brand.dbId && window._labeesRenderBrandProducts) {
      window
        ._labeesRenderBrandProducts(brand.dbId)
        .then((markup) => {
          if (!markup || $("[data-category-title]").textContent !== brand.name)
            return;
          productHost.innerHTML = markup;
          $("[data-category-count]").textContent = productHost.querySelectorAll(
            ".bt-product",
          ).length;
          document.dispatchEvent(new CustomEvent("labees:catalog-updated"));
          syncFavoriteButtons();
        })
        .catch(() => {
          // The already-rendered homepage sample remains available offline.
        });
    }
  };
  document.addEventListener("click", (e) => {
    const card = e.target.closest(".bt-brand-card");
    if (!card) return;
    const id = card.dataset.brand;
    if (!id) return;
    if (e.target.closest("[data-follow-brand]")) {
      e.preventDefault();
      e.stopPropagation();
      void toggleBrand(id);
      return;
    }
    openBrand(id);
  });
  document.addEventListener("keydown", (e) => {
    const card = e.target.closest(".bt-brand-card");
    if (card === e.target && (e.key === "Enter" || e.key === " ")) {
      e.preventDefault();
      openBrand(card.dataset.brand);
    }
  });
  document.addEventListener("click", (e) => {
    const brandLabel = e.target.closest(".bt-product__brand");
    if (!brandLabel) return;
    mergeManagedBrands();
    const productCard = brandLabel.closest(".bt-product");
    const brandId = productCard?.dataset.brandId;
    const brandKey = productCard?.dataset.brandKey;
    const brandName = brandLabel.textContent.trim();
    const match =
      (brandKey && brandMeta[brandKey] && [brandKey, brandMeta[brandKey]]) ||
      (brandId &&
        Object.entries(brandMeta).find(([, brand]) => brand.dbId === brandId)) ||
      Object.entries(brandMeta).find(([, brand]) => brand.name === brandName);
    if (!match) return;
    e.preventDefault();
    e.stopPropagation();
    openBrand(match[0]);
  });
  $("[data-category-follow]")?.addEventListener("click", (e) => {
    e.stopPropagation();
    const id = e.currentTarget.dataset.brandId;
    if (id) {
      void toggleBrand(id);
    }
  });

  const updateCounts = () => {
    $$("[data-cart-count]").forEach(
      (el) => (el.textContent = cart.reduce((n, p) => n + p.qty, 0)),
    );
    $$("[data-favorite-count]").forEach(
      (el) => (el.textContent = favorites.length),
    );
  };
  const addCart = (p) => {
    const found = cart.find((x) => x.id === p.id);
    found ? found.qty++ : cart.push({ ...cleanProduct(p), qty: 1 });
    write("labees-preview-cart", cart);
    updateCounts();
    renderCart();
    toast(
      `${p.name} added to your bag${p.orderable === false ? " · designer availability pending" : ""}`,
    );
  };
  const renderCart = () => {
    const host = $("[data-cart-items]");
    if (!host) return;
    if (!cart.length) {
      host.innerHTML =
        '<div class="bt-empty">Your bag is empty.<br>Explore Hot Picks or Latest Drops.</div>';
    } else
      host.innerHTML = cart
        .map(
          (p) =>
            `<article class="bt-cart-item" data-id="${p.id}"><img src="${p.image}" alt=""><div><h3>${p.name}</h3><p>${money(p.price)}</p>${p.orderable === false ? '<small class="bt-cart-item__notice">Designer inventory pending</small>' : ""}<div class="bt-qty"><button data-qty="-1">−</button><span>${p.qty}</span><button data-qty="1">+</button></div></div><button class="bt-close" data-remove aria-label="Remove">×</button></article>`,
        )
        .join("");
    const total = cart.reduce((n, p) => n + p.price * p.qty, 0);
    $("[data-cart-total]").textContent = money(total);
    $$("[data-qty]", host).forEach((b) =>
      b.addEventListener("click", () => {
        const p = cart.find((x) => x.id === b.closest("[data-id]").dataset.id);
        p.qty += Number(b.dataset.qty);
        if (p.qty < 1) cart = cart.filter((x) => x.id !== p.id);
        write("labees-preview-cart", cart);
        updateCounts();
        renderCart();
      }),
    );
    $$("[data-remove]", host).forEach((b) =>
      b.addEventListener("click", () => {
        cart = cart.filter((x) => x.id !== b.closest("[data-id]").dataset.id);
        write("labees-preview-cart", cart);
        updateCounts();
        renderCart();
      }),
    );
  };
  const toggleFavorite = (p) => {
    favorites.some((x) => x.id === p.id)
      ? (favorites = favorites.filter((x) => x.id !== p.id))
      : favorites.push(cleanProduct(p));
    write("labees-preview-favorites", favorites);
    updateCounts();
    syncFavoriteButtons();
    toast(
      favorites.some((x) => x.id === p.id)
        ? "Saved to favorites"
        : "Removed from favorites",
    );
  };
  const syncFavoriteButtons = () => {
    $$(".bt-product").forEach((card) => {
      const p = productFrom(card),
        buttons = $$(".bt-product__actions button", card),
        saved = favorites.some((x) => x.id === p.id);
      if (buttons[0]) {
        buttons[0].innerHTML = heartIcon(saved);
        buttons[0].classList.toggle("is-active", saved);
        buttons[0].setAttribute("aria-pressed", saved);
      }
      if (buttons[1]) buttons[1].innerHTML = eyeIcon;
    });
  };
  const renderFavorites = () => {
    const host = $("[data-favorite-items]");
    if (!favorites.length) {
      host.innerHTML =
        '<div class="bt-empty">No saved pieces yet.<br>Tap the heart on a product to keep it here.</div>';
      return;
    }
    host.innerHTML = favorites
      .map(
        (p) =>
          `<article class="bt-cart-item" data-id="${p.id}"><img src="${p.image}" alt=""><div><h3>${p.name}</h3><p>${money(p.price)}</p><button class="bt-link" data-fav-add>Add to bag</button></div><button class="bt-close" data-fav-remove>×</button></article>`,
      )
      .join("");
    $$("[data-fav-add]", host).forEach((b) =>
      b.addEventListener("click", () =>
        addCart(
          favorites.find((x) => x.id === b.closest("[data-id]").dataset.id),
        ),
      ),
    );
    $$("[data-fav-remove]", host).forEach((b) =>
      b.addEventListener("click", () => {
        favorites = favorites.filter(
          (x) => x.id !== b.closest("[data-id]").dataset.id,
        );
        write("labees-preview-favorites", favorites);
        updateCounts();
        syncFavoriteButtons();
        renderFavorites();
      }),
    );
  };

  const openQuick = (p, push = true) => {
    activeProduct = cleanProduct(p);
    const images = activeProduct.images?.filter(Boolean).length
      ? activeProduct.images.filter(Boolean)
      : [activeProduct.image];
    let imageIndex = 0;
    const showImage = (index) => {
      const main = $("[data-quick-image]");
      main.classList.add("is-switching");
      setTimeout(() => {
        imageIndex = (index + images.length) % images.length;
        main.src = images[imageIndex];
        main.alt = `${activeProduct.name} image ${imageIndex + 1}`;
        $$("[data-pdp-thumbs] img").forEach((img, i) =>
          img.classList.toggle("is-active", i === imageIndex),
        );
        requestAnimationFrame(() => main.classList.remove("is-switching"));
      }, 180);
    };
    $("[data-quick-name]").textContent = activeProduct.name;
    $("[data-pdp-brand]").textContent =
      activeProduct.brand || "Labees Designer";
    $("[data-pdp-description]").textContent =
      activeProduct.description ||
      "Curated through Labees. Delivery availability and final options are confirmed before checkout.";
    $("[data-pdp-thumbs]").innerHTML = images
      .map(
        (src, i) =>
          `<img src="${src}" alt="${activeProduct.name} thumbnail ${i + 1}" class="${i === 0 ? "is-active" : ""}">`,
      )
      .join("");
    $$("[data-pdp-thumbs] img").forEach(
      (thumb, i) => (thumb.onclick = () => showImage(i)),
    );
    $("[data-pdp-prev]").onclick = () => showImage(imageIndex - 1);
    $("[data-pdp-next]").onclick = () => showImage(imageIndex + 1);
    $("[data-pdp-prev]").hidden = images.length < 2;
    $("[data-pdp-next]").hidden = images.length < 2;
    const sourceVariants = activeProduct.variants.length
      ? activeProduct.variants
      : [
          {
            index: activeProduct.variantIndex || 0,
            size: "One Size",
            color: "As shown",
            colorHex: activeProduct.colors[0] || "#171717",
            price: activeProduct.originalPrice || activeProduct.price,
            stock: 1,
            imagePaths: [],
          },
        ];
    const isAvailable = (variant) =>
      activeProduct.madeToOrder || Number(variant.stock) > 0;
    let selectedVariant =
      sourceVariants.find(
        (variant) =>
          variant.index === activeProduct.variantIndex && isAvailable(variant),
      ) ||
      sourceVariants.find(isAvailable) ||
      sourceVariants[0];
    const sizes = [...new Set(sourceVariants.map((variant) => variant.size))];
    const colors = [
      ...new Map(
        sourceVariants.map((variant) => [
          `${variant.color}|${variant.colorHex}`,
          { name: variant.color, hex: variant.colorHex },
        ]),
      ).values(),
    ];
    const discountedPrice = (variant) => {
      const base = Number(variant?.price ?? activeProduct.originalPrice);
      if (!activeProduct.discount) return base || activeProduct.price;
      return activeProduct.discountType === "fixed"
        ? Math.max(0, base - activeProduct.discount)
        : base * (1 - activeProduct.discount / 100);
    };
    const renderVariant = () => {
      activeProduct.variantIndex = selectedVariant.index;
      activeProduct.qty = Math.max(1, activeProduct.minOrderQty);
      const price = discountedPrice(selectedVariant);
      const original = Number(
        selectedVariant?.price ?? activeProduct.originalPrice ?? price,
      );
      activeProduct.price = price;
      const hasDiscount =
        activeProduct.discount > 0 &&
        original > price;
      $("[data-quick-price]").innerHTML = hasDiscount
        ? `<s>${money(original)}</s><span class="is-sale">${money(price)}</span>`
        : `<span>${money(price)}</span>`;
      const badge = $("[data-pdp-sale-badge]");
      badge.hidden = !hasDiscount;
      badge.textContent =
        activeProduct.discountType === "fixed"
          ? `SAVE ${money(activeProduct.discount)}`
          : `${Math.round(activeProduct.discount)}% OFF`;
      $$("[data-pdp-sizes] .bt-option").forEach((button) => {
        const matching = sourceVariants.filter(
          (variant) =>
            variant.size === button.dataset.size &&
            variant.color === selectedVariant.color,
        );
        button.disabled = !matching.some(isAvailable);
        button.classList.toggle(
          "is-active",
          button.dataset.size === selectedVariant.size,
        );
      });
      $$("[data-pdp-colors] .bt-swatch").forEach((button) => {
        const matching = sourceVariants.filter(
          (variant) =>
            variant.color === button.dataset.color &&
            variant.size === selectedVariant.size,
        );
        button.disabled = !matching.some(isAvailable);
        button.classList.toggle(
          "is-selected",
          button.dataset.color === selectedVariant.color,
        );
      });
      const available = isAvailable(selectedVariant);
      const stock = $("[data-pdp-stock]");
      stock.classList.toggle("is-sold-out", !available);
      stock.textContent =
        activeProduct.orderable === false
          ? "Designer availability will be confirmed before purchase"
          : activeProduct.madeToOrder
            ? "Made to order"
            : available
              ? selectedVariant.stock <= 5
                ? `Only ${selectedVariant.stock} left in stock`
                : "In stock and ready to order"
              : "This option is sold out";
      const note = $("[data-pdp-order-note]");
      note.hidden = !activeProduct.madeToOrder;
      note.textContent = activeProduct.madeToOrder
        ? `Made especially for you${activeProduct.deliveryTime ? ` · estimated ${activeProduct.deliveryTime} days` : ""}${activeProduct.measurementFields.length ? ` · measurements required: ${activeProduct.measurementFields.join(", ")}` : ""}.`
        : "";
      const add = $("[data-quick-add]");
      add.disabled = !available;
      add.textContent = available
        ? activeProduct.orderable === false
          ? `ADD TO BAG — CHECK AVAILABILITY`
          : `ADD TO CART — ${money(price)}`
        : "SOLD OUT";
    };
    $("[data-pdp-sizes]").innerHTML = sizes
      .map(
        (size) =>
          `<button class="bt-option" data-size="${size}">${size}</button>`,
      )
      .join("");
    $("[data-pdp-colors]").innerHTML = colors
      .map(
        (color) =>
          `<button class="bt-swatch" data-color="${color.name}" style="background:${color.hex}" aria-label="Select ${color.name}" title="${color.name}"></button>`,
      )
      .join("");
    $$("[data-pdp-sizes] .bt-option").forEach((button) => {
      button.onclick = () => {
        const matches = sourceVariants.filter(
          (variant) => variant.size === button.dataset.size,
        );
        selectedVariant =
          matches.find(
            (variant) =>
              variant.color === selectedVariant.color && isAvailable(variant),
          ) ||
          matches.find(isAvailable) ||
          matches[0];
        renderVariant();
      };
    });
    $$("[data-pdp-colors] .bt-swatch").forEach((button) => {
      button.onclick = () => {
        const matches = sourceVariants.filter(
          (variant) => variant.color === button.dataset.color,
        );
        selectedVariant =
          matches.find(
            (variant) =>
              variant.size === selectedVariant.size && isAvailable(variant),
          ) ||
          matches.find(isAvailable) ||
          matches[0];
        renderVariant();
      };
    });
    renderVariant();
    $$(".bt-pdp__accordion").forEach((item) => {
      item.classList.remove("is-open");
      const button = $("button", item);
      button.setAttribute("aria-expanded", "false");
      button.onclick = () => {
        const open = !item.classList.contains("is-open");
        $$(".bt-pdp__accordion").forEach((x) => {
          x.classList.remove("is-open");
          $("button", x).setAttribute("aria-expanded", "false");
        });
        item.classList.toggle("is-open", open);
        button.setAttribute("aria-expanded", String(open));
      };
    });
    const wish = $("[data-pdp-wish]");
    const syncWish = () => {
      const saved = favorites.some((x) => x.id === activeProduct.id);
      wish.textContent = `${saved ? "♥" : "♡"} ${saved ? "SAVED TO WISHLIST" : "ADD TO WISHLIST"}`;
      wish.classList.toggle("is-active", saved);
    };
    wish.onclick = () => {
      toggleFavorite(activeProduct);
      syncWish();
    };
    syncWish();
    const related = $("[data-pdp-related]");
    const others = catalog()
      .filter((x) => x.id !== activeProduct.id)
      .sort(
        (a, b) =>
          Number(
            b.departments.some((d) => activeProduct.departments.includes(d)),
          ) -
          Number(
            a.departments.some((d) => activeProduct.departments.includes(d)),
          ),
      )
      .slice(0, 5);
    related.innerHTML = others.map(productCardHTML).join("");
    const relCarousel = related.closest("[data-carousel]");
    const track = $(".bt-products-track", relCarousel);
    $(".prev", relCarousel).onclick = () =>
      track.scrollBy({ left: -track.clientWidth * 0.8, behavior: "smooth" });
    $(".next", relCarousel).onclick = () =>
      track.scrollBy({ left: track.clientWidth * 0.8, behavior: "smooth" });
    openUI("quick");
    $("#bt-quick").scrollTop = 0;
    showImage(0);
    syncFavoriteButtons();
    setViewHistory({ view: "product", id: activeProduct.id }, push);
  };
  window._labeesToggleFavorite = toggleFavorite;
  window._labeesOpenQuick = openQuick;
  document.addEventListener("click", (e) => {
    const card = e.target.closest(".bt-product");
    if (!card) return;
    // The brand handler opens the designer page. Do not let this later
    // document handler open the product modal as well.
    if (e.target.closest(".bt-product__brand")) return;
    const actions = $$(".bt-product__actions button", card);
    const product = productFrom(card);
    if (!product) return;
    if (e.target.closest(".bt-swatch")) {
      const swatch = e.target.closest(".bt-swatch");
      $$(".bt-swatch", swatch.parentElement).forEach((x) =>
        x.classList.remove("is-selected"),
      );
      swatch.classList.add("is-selected");
      e.stopPropagation();
      return;
    }
    if (e.target.closest("button") === actions[0]) {
      e.preventDefault();
      e.stopPropagation();
      toggleFavorite(product);
      return;
    }
    if (
      e.target.closest("button") === actions[1] ||
      e.target.closest(".bt-product__choose")
    ) {
      e.preventDefault();
      e.stopPropagation();
      openQuick(product);
      return;
    }
    openQuick(product);
  });
  $$(".bt-product").forEach((card) => (card.style.cursor = "pointer"));
  $$(".bt-swatches").forEach((group) => {
    $$(".bt-swatch", group).forEach((swatch, i) => {
      swatch.setAttribute("role", "button");
      swatch.setAttribute("tabindex", "0");
      swatch.setAttribute("aria-label", `Select colour ${i + 1}`);
      if (i === 0) swatch.classList.add("is-selected");
      const select = () => {
        $$(".bt-swatch", group).forEach((x) =>
          x.classList.remove("is-selected"),
        );
        swatch.classList.add("is-selected");
      };
      swatch.addEventListener("click", select);
      swatch.addEventListener("keydown", (e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          select();
        }
      });
    });
  });
  $$(".bt-option").forEach((b) =>
    b.addEventListener("click", () => {
      const group = b.parentElement;
      $$(".bt-option", group).forEach((x) => x.classList.remove("is-active"));
      b.classList.add("is-active");
    }),
  );
  const editorialProducts = {
    "long-sleeve-shirt": {
      name: "Filled Shirt Jacket",
      price: 197,
      image: "assets/boutique/new-arrival-poster.jpg",
      images: [
        "assets/boutique/new-arrival-poster.jpg",
        "assets/boutique/p2.webp",
      ],
      brand: "Desert Rose",
      departments: ["women", "men"],
      categories: ["tops"],
      description:
        "A filled shirt jacket selected for effortless transitional layering.",
    },
    "oversize-bomber-jacket": {
      name: "Oversize Bomber",
      price: 288,
      image: "assets/boutique/new-bomber.jpg",
      images: ["assets/boutique/new-bomber.jpg", "assets/boutique/p1.webp"],
      brand: "Noor Modest",
      departments: ["women"],
      categories: ["outerwear"],
      description:
        "A sculpted oversized bomber with a modern cropped proportion.",
    },
    "wide-leg-tailored": {
      name: "Straight Jean",
      price: 288,
      image: "assets/boutique/new-jean.webp",
      images: ["assets/boutique/new-jean.webp", "assets/boutique/s2p2.webp"],
      brand: "Noor Modest",
      departments: ["women"],
      categories: ["bottoms"],
      description: "A clean straight-leg jean with a relaxed contemporary fit.",
    },
  };
  $$("[data-editorial-product]").forEach((link) =>
    link.addEventListener("click", (event) => {
      event.preventDefault();
      const id = link.dataset.editorialProduct;
      const product =
        catalog().find((item) => item.id === id) ||
        cleanProduct({
          id,
          qty: 1,
          colors: ["#171717"],
          ...editorialProducts[id],
        });
      openQuick(product);
    }),
  );
  $("[data-quick-add]")?.addEventListener("click", () => {
    if (activeProduct) {
      addCart(activeProduct);
      closeUI();
      openUI("cart");
    }
  });

  let filter = "All";
  const renderSearch = (query) => {
    const q = query.trim().toLowerCase();
    let items = catalog().filter((p) => !q || p.name.toLowerCase().includes(q));
    if (filter !== "All")
      items = items.filter((_, i) =>
        filter === "Women" || filter === "Accessories" ? true : i % 2 === 0,
      );
    $(".bt-search-results").innerHTML = items.length
      ? items
          .slice(0, 8)
          .map(
            (p) =>
              `<button class="bt-search-result bt-icon" data-search-id="${p.id}"><img src="${p.image}" alt=""><span><h3>${p.name}</h3><p>${money(p.price)}</p></span></button>`,
          )
          .join("")
      : '<div class="bt-empty">No matching pieces found.</div>';
    $$("[data-search-id]").forEach((b) =>
      b.addEventListener("click", () =>
        openQuick(catalog().find((p) => p.id === b.dataset.searchId)),
      ),
    );
  };
  $(".bt-search-input")?.addEventListener("input", (e) =>
    renderSearch(e.target.value),
  );
  $$(".bt-chip").forEach((b) =>
    b.addEventListener("click", () => {
      $$(".bt-chip").forEach((x) => x.classList.remove("is-active"));
      b.classList.add("is-active");
      filter = b.dataset.filter;
      renderSearch($(".bt-search-input").value);
    }),
  );

  const checkoutForm = $("[data-checkout-form]");
  const dohaCenter = { lat: 25.2854, lng: 51.531 };
  const qatarBounds = {
    south: 24.3,
    north: 26.3,
    west: 50.6,
    east: 52.0,
  };
  let addressMap;
  let addressMarker;

  const isInsideQatar = ({ lat, lng }) =>
    lat >= qatarBounds.south &&
    lat <= qatarBounds.north &&
    lng >= qatarBounds.west &&
    lng <= qatarBounds.east;

  const reverseFillAddress = async ({ lat, lng }) => {
    try {
      const response = await fetch(
        `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${encodeURIComponent(lat)}&lon=${encodeURIComponent(lng)}&accept-language=en`,
      );
      if (!response.ok) return;
      const result = await response.json();
      const address = result.address || {};
      const street = [address.house_number, address.road || address.pedestrian]
        .filter(Boolean)
        .join(" ");
      if (street && !checkoutForm.elements.street.value.trim())
        checkoutForm.elements.street.value = street;
      if (!checkoutForm.elements.city.value.trim())
        checkoutForm.elements.city.value =
          address.city || address.town || address.municipality || "Doha";
      if (!checkoutForm.elements.district.value.trim())
        checkoutForm.elements.district.value =
          address.suburb || address.neighbourhood || address.city_district || "";
    } catch {
      // A reverse-geocoding failure must not discard a customer-selected pin.
    }
  };

  const setDeliveryPoint = (lat, lng, { move = true, reverse = true } = {}) => {
    const point = { lat: Number(lat), lng: Number(lng) };
    const status = $("[data-location-status]");
    if (!Number.isFinite(point.lat) || !Number.isFinite(point.lng)) return false;
    if (!isInsideQatar(point)) {
      status.textContent = "Please choose a delivery point inside Qatar.";
      status.classList.add("is-error");
      return false;
    }
    checkoutForm.elements.latitude.value = point.lat.toFixed(6);
    checkoutForm.elements.longitude.value = point.lng.toFixed(6);
    status.textContent = `Delivery pin confirmed · ${point.lat.toFixed(5)}, ${point.lng.toFixed(5)}`;
    status.classList.remove("is-error");
    if (addressMap && window.L) {
      if (!addressMarker) {
        addressMarker = window.L.marker(point, { draggable: true }).addTo(addressMap);
        addressMarker.on("dragend", () => {
          const next = addressMarker.getLatLng();
          setDeliveryPoint(next.lat, next.lng, { move: false });
        });
      } else {
        addressMarker.setLatLng(point);
      }
      if (move) addressMap.setView(point, Math.max(addressMap.getZoom(), 16));
    }
    if (reverse) void reverseFillAddress(point);
    return true;
  };

  const ensureAddressMap = () => {
    const host = $("[data-address-map]");
    const status = $("[data-location-status]");
    if (!host || addressMap) {
      addressMap?.invalidateSize();
      return;
    }
    if (!window.L) {
      status.textContent = "The delivery map could not load. Refresh and try again.";
      status.classList.add("is-error");
      return;
    }
    addressMap = window.L.map(host, {
      maxBounds: [
        [qatarBounds.south, qatarBounds.west],
        [qatarBounds.north, qatarBounds.east],
      ],
      maxBoundsViscosity: 0.8,
    }).setView(dohaCenter, 12);
    window.L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: "&copy; OpenStreetMap contributors",
    }).addTo(addressMap);
    addressMap.on("click", (event) =>
      setDeliveryPoint(event.latlng.lat, event.latlng.lng),
    );
    const savedLat = Number(checkoutForm.elements.latitude.value);
    const savedLng = Number(checkoutForm.elements.longitude.value);
    if (savedLat && savedLng) setDeliveryPoint(savedLat, savedLng);
  };

  $("[data-use-location]")?.addEventListener("click", () => {
    const status = $("[data-location-status]");
    if (!navigator.geolocation) {
      status.textContent = "Location is not available in this browser.";
      status.classList.add("is-error");
      return;
    }
    status.textContent = "Finding your location…";
    navigator.geolocation.getCurrentPosition(
      (position) =>
        setDeliveryPoint(
          position.coords.latitude,
          position.coords.longitude,
        ),
      () => {
        status.textContent =
          "Location access was not allowed. Click the map to place the pin manually.";
        status.classList.add("is-error");
      },
      { enableHighAccuracy: true, timeout: 12000 },
    );
  });

  const renderCheckout = () => {
    const host = $("[data-checkout-items]");
    host.innerHTML = cart
      .map(
        (p) =>
          `<div class="bt-checkout-line"><img src="${p.image}" alt=""><div><h4>${p.name}</h4><p>Qty ${p.qty} · ${p.brand || "Labees Designer"}</p>${p.orderable === false ? '<small class="bt-cart-item__notice">Awaiting designer inventory</small>' : ""}</div><strong>${money(p.price * p.qty)}</strong></div>`,
      )
      .join("");
    $("[data-checkout-total]").textContent = money(
      cart.reduce((sum, p) => sum + p.price * p.qty, 0),
    );
  };
  $("[data-test-checkout]")?.addEventListener("click", () => {
    if (!cart.length) {
      toast("Your bag is empty");
      return;
    }
    renderCheckout();
    openUI("checkout");
    setTimeout(ensureAddressMap, 80);
  });
  $("[data-checkout-back]")?.addEventListener("click", () => openUI("cart"));
  checkoutForm?.addEventListener("submit", async (e) => {
    e.preventDefault();
    const error = $("[data-checkout-error]"),
      button = $("[data-place-order]"),
      token = localStorage.getItem("labees-auth-token");
    error.textContent = "";
    if (!token) {
      error.textContent = "Please sign in before placing your order.";
      setTimeout(() => openUI("login"), 700);
      return;
    }
    const valid = cart.filter((p) => p.orderable !== false && /^[0-9a-f]{24}$/i.test(p.id));
    if (valid.length !== cart.length) {
      error.textContent =
        "One or more editorial pieces are waiting for designer inventory. Remove those pieces before placing an order.";
      return;
    }
    button.disabled = true;
    button.textContent = "Placing your order…";
    const fields = Object.fromEntries(new FormData(e.target));
    const headers = {
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`,
      "Accept-Language": "en",
    };
    try {
      const coordinates = {
        lat: Number(fields.latitude),
        lng: Number(fields.longitude),
      };
      if (!isInsideQatar(coordinates))
        throw new Error("Choose a delivery point on the Qatar map before placing your order.");
      const merge = await fetch(
        "https://labees-api-ckrrjnwmfq-ww.a.run.app/api/v1/cart/merge",
        {
          method: "POST",
          headers,
          body: JSON.stringify({
            items: valid.map((p) => ({
              productId: p.id,
              variantIndex: p.variantIndex ?? 0,
              quantity: p.qty,
            })),
          }),
        },
      );
      if (!merge.ok) throw new Error("Could not synchronize your bag");
      const cartRes = await fetch(
        "https://labees-api-ckrrjnwmfq-ww.a.run.app/api/v1/cart",
        { headers },
      );
      if (!cartRes.ok) throw new Error("Could not load your checkout");
      const serverCart = (await cartRes.json()).data;
      const address = {
        fullName: fields.fullName,
        phone: fields.phone,
        street: fields.street,
        city: fields.city || "Doha",
        postalCode: "00000",
        country: "QAT",
        coordinates,
        district: fields.district || undefined,
        buildingNumber: fields.buildingNumber || undefined,
        apartmentNumber: fields.apartmentNumber || undefined,
        landmarks: fields.landmarks || undefined,
        label: fields.addressLabel || "Home",
      };
      if (fields.saveAddress === "on") {
        const savedAddress = await fetch(
          "https://labees-api-ckrrjnwmfq-ww.a.run.app/api/v1/addresses",
          {
            method: "POST",
            headers,
            body: JSON.stringify({
              ...address,
              country: "Qatar",
              label: fields.addressLabel || "Home",
              isDefault: false,
            }),
          },
        );
        if (!savedAddress.ok) {
          const savedBody = await savedAddress.json().catch(() => ({}));
          throw new Error(
            savedBody?.error?.message ||
              savedBody?.error ||
              "Your address could not be saved.",
          );
        }
      }
      for (const group of serverCart.brandGroups || []) {
        const response = await fetch(
          "https://labees-api-ckrrjnwmfq-ww.a.run.app/api/v1/checkout",
          {
            method: "POST",
            headers,
            body: JSON.stringify({
              brandId: group.brand.id,
              shippingAddress: address,
              acceptPriceChanges: true,
            }),
          },
        );
        if (!response.ok) {
          const body = await response.json().catch(() => ({}));
          throw new Error(body.error || "The order could not be placed");
        }
      }
      cart = [];
      write("labees-preview-cart", cart);
      updateCounts();
      renderCart();
      closeUI();
      toast("Your order has been placed successfully");
    } catch (err) {
      error.textContent =
        err.message || "Checkout could not be completed. Please try again.";
    } finally {
      button.disabled = false;
      button.textContent = "Place order securely";
    }
  });

  const supportApi =
    "https://labees-api-ckrrjnwmfq-ww.a.run.app/api/v1";
  const supportHeaders = () => {
    const headers = { "Content-Type": "application/json", "Accept-Language": "en" };
    const token = localStorage.getItem("labees-auth-token");
    if (token) headers.Authorization = `Bearer ${token}`;
    return headers;
  };
  const supportError = async (response, fallback) => {
    const body = await response.json().catch(() => ({}));
    return body.message || body.error || fallback;
  };
  async function refreshSupport() {
    const whatsapp = $("[data-support-whatsapp]");
    const contact = $("[data-support-contact]");
    const form = $("[data-support-form]");
    const authNote = $("[data-support-auth-note]");
    const ticketsHost = $("[data-support-tickets]");
    try {
      const response = await fetch(`${supportApi}/help/contact-info`, {
        headers: { "Accept-Language": "en" },
      });
      if (!response.ok) throw new Error("Contact details are unavailable");
      const info = (await response.json()).data;
      const number = String(info.whatsapp || "").replace(/\D/g, "");
      whatsapp.textContent = "Chat on WhatsApp";
      whatsapp.href = number
        ? `https://wa.me/${number}?text=${encodeURIComponent("Hello Labees Support, I need help with an order.")}`
        : "#";
      whatsapp.setAttribute("aria-disabled", String(!number));
      contact.textContent = `${info.email}${info.phone ? ` · ${info.phone}` : ""}\n${info.workingHours || ""}`;
    } catch (_) {
      whatsapp.href = "mailto:support@labees.com";
      whatsapp.textContent = "Email Labees Support";
      contact.textContent = "support@labees.com";
    }
    const token = localStorage.getItem("labees-auth-token");
    form.classList.toggle("is-locked", !token);
    if (!token) {
      authNote.innerHTML =
        'Sign in to create and track a private support ticket. <button class="bt-link" type="button" data-support-sign-in>Sign in</button>';
      $("[data-support-sign-in]")?.addEventListener("click", () =>
        openUI("login"),
      );
      ticketsHost.innerHTML = "";
      return;
    }
    authNote.textContent =
      "We will keep the ticket linked to your Labees account and order history.";
    ticketsHost.innerHTML = '<p class="bt-support__status">Loading your tickets…</p>';
    try {
      const response = await fetch(`${supportApi}/help/tickets?page=1&limit=5`, {
        headers: supportHeaders(),
      });
      if (!response.ok) throw new Error(await supportError(response, "Could not load tickets"));
      const tickets = (await response.json()).data?.tickets || [];
      ticketsHost.innerHTML = tickets.length
        ? `<h3>Your recent tickets</h3>${tickets
            .map(
              (ticket) =>
                `<div class="bt-support__ticket-row"><strong>${ticket.ticketNumber} · ${ticket.subject}</strong><span>${String(ticket.status).replaceAll("_", " ")} · ${new Date(ticket.updatedAt).toLocaleDateString()}</span></div>`,
            )
            .join("")}`
        : "";
    } catch (error) {
      ticketsHost.innerHTML = `<p class="bt-support__status is-error">${error.message}</p>`;
    }
  }
  $$("[data-support-topic]").forEach((link) =>
    link.addEventListener("click", (event) => {
      event.preventDefault();
      const select = $('[data-support-form] [name="type"]');
      if (select) select.value = link.dataset.supportTopic;
      openUI("support");
    }),
  );
  $("[data-support-form]")?.addEventListener("submit", async (event) => {
    event.preventDefault();
    const form = event.currentTarget;
    const status = $("[data-support-status]");
    const button = $('button[type="submit"]', form);
    const token = localStorage.getItem("labees-auth-token");
    status.classList.remove("is-error");
    if (!token) {
      status.textContent = "Please sign in before creating a ticket.";
      status.classList.add("is-error");
      openUI("login");
      return;
    }
    const fields = Object.fromEntries(new FormData(form));
    const payload = {
      type: fields.type,
      subject: String(fields.subject).trim(),
      description: String(fields.description).trim(),
      source: "web",
      ...(fields.relatedOrderId
        ? { relatedOrderId: String(fields.relatedOrderId).trim() }
        : {}),
    };
    button.disabled = true;
    button.textContent = "Sending…";
    try {
      const response = await fetch(`${supportApi}/help/tickets`, {
        method: "POST",
        headers: supportHeaders(),
        body: JSON.stringify(payload),
      });
      if (!response.ok) throw new Error(await supportError(response, "Could not create the ticket"));
      const ticket = (await response.json()).data;
      form.reset();
      status.textContent = `Ticket ${ticket.ticketNumber} was created. Labees Support can now follow up in the admin inbox.`;
      await refreshSupport();
    } catch (error) {
      status.textContent = error.message || "Could not create the ticket.";
      status.classList.add("is-error");
    } finally {
      button.disabled = false;
      button.textContent = "Send to Labees Support";
    }
  });
  $("[data-newsletter-form]")?.addEventListener("submit", async (event) => {
    event.preventDefault();
    const form = event.currentTarget;
    const input = $("input[type=email]", form);
    const button = $("button[type=submit]", form);
    const status = $("[data-newsletter-status]");
    const email = input.value.trim().toLowerCase();
    if (!input.checkValidity()) {
      input.reportValidity();
      return;
    }
    button.disabled = true;
    button.textContent = "Subscribing…";
    status.textContent = "";
    try {
      const response = await fetch(
        "https://formsubmit.co/ajax/support@labees.com",
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Accept: "application/json",
          },
          body: JSON.stringify({
            email,
            _subject: "New Labees newsletter subscriber",
            message: email + " subscribed to Labees website updates.",
            _template: "table",
          }),
        },
      );
      if (!response.ok) throw new Error("Subscription could not be saved");
      const subscriptions = read("labees-newsletter-subscriptions", []);
      if (!subscriptions.includes(email)) {
        write("labees-newsletter-subscriptions", [...subscriptions, email]);
      }
      form.reset();
      status.textContent = "You’re subscribed. Welcome to Labees.";
      toast("You’re subscribed to Labees updates");
    } catch (_) {
      status.textContent =
        "We could not subscribe you right now. Please try again.";
    } finally {
      button.disabled = false;
      button.textContent = "Subscribe now";
    }
  });
  $$('#bt-mega a[href="#popular-brands"]').forEach((link) =>
    link.addEventListener("click", (e) => {
      const id = Object.keys(brandMeta).find(
        (key) => brandMeta[key].name === link.textContent.trim(),
      );
      if (id) {
        e.preventDefault();
        openBrand(id);
      }
    }),
  );
  if (!history.state)
    history.replaceState(
      { labeesView: false, view: "home" },
      "",
      location.href,
    );
  window.addEventListener("popstate", (e) => {
    const state = e.state;
    closeUI();
    if (!state?.labeesView) return;
    if (state.view === "category")
      openCategory(state.department, state.category, false);
    if (state.view === "brand") openBrand(state.id, false);
    if (state.view === "product") {
      const product = catalog().find((p) => p.id === state.id);
      if (product) openQuick(product, false);
    }
  });
  let openedInitialHash = false;
  const openInitialHashView = () => {
    if (openedInitialHash) return;
    if (location.hash === "#login" || location.hash === "#support") {
      openedInitialHash = true;
      openUI(location.hash.slice(1));
      return;
    }
    const match = location.hash.match(/^#product\/([^/]+)$/);
    if (!match) return;
    const product = catalog().find((item) => item.id === match[1]);
    if (!product) return;
    openedInitialHash = true;
    openQuick(product, false);
  };
  document.addEventListener("labees:catalog-updated", openInitialHashView);
  window._labeesOpenCategory = openCategory;
  window._labeesOpenProductById = (id) => {
    const product = catalog().find((item) => item.id === id);
    if (product) openQuick(product);
  };
  window._labeesOpenBrandByDbId = (dbId) => {
    mergeManagedBrands();
    const id = Object.keys(brandMeta).find((key) => brandMeta[key].dbId === dbId);
    if (id) openBrand(id);
  };
  setTimeout(openInitialHashView, 0);
  if (!localStorage.getItem("labees-auth-token")) {
    followedBrands = [];
    localStorage.removeItem("labees-preview-followed-brands");
  }
  updateCounts();
  syncFavoriteButtons();
  syncBrandButtons();
  renderCart();
});
