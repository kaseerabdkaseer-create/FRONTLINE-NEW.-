(() => {
  "use strict";
  const root = document.documentElement;
  const languageButton = document.querySelector("[data-language-toggle]");
  const menuButton = document.querySelector("[data-menu-toggle]");
  const navigation = document.querySelector("[data-main-nav]");
  const progress = document.querySelector("[data-scroll-progress]");
  const year = document.querySelector("[data-year]");
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  if (year) year.textContent = String(new Date().getFullYear());

  function setLanguage(nextLanguage) {
    const language = nextLanguage === "en" ? "en" : "ar";
    root.lang = language;
    root.dir = language === "ar" ? "rtl" : "ltr";
    document.querySelectorAll("[data-ar][data-en]").forEach((element) => {
      element.textContent = element.getAttribute("data-" + language) || "";
    });
    document.querySelectorAll("img[data-alt-ar][data-alt-en]").forEach((image) => {
      image.alt = image.getAttribute("data-alt-" + language) || "";
    });
    document.querySelectorAll("[data-placeholder-ar][data-placeholder-en]").forEach((element) => {
      element.placeholder = element.getAttribute("data-placeholder-" + language) || "";
    });
    if (languageButton) {
      languageButton.textContent = language === "ar" ? "EN" : "ع";
      languageButton.setAttribute("aria-label", language === "ar" ? "Switch language to English" : "التبديل إلى العربية");
      languageButton.setAttribute("aria-pressed", String(language === "en"));
    }
    try { localStorage.setItem("frontline-site-language", language); } catch (_) {}
  }

  let preferredLanguage = "ar";
  try {
    const stored = localStorage.getItem("frontline-site-language");
    if (stored === "ar" || stored === "en") preferredLanguage = stored;
  } catch (_) {}
  setLanguage(preferredLanguage);

  if (languageButton) {
    languageButton.addEventListener("click", () => {
      setLanguage(root.lang === "ar" ? "en" : "ar");
    });
  }

  if (menuButton && navigation) {
    menuButton.addEventListener("click", () => {
      const open = navigation.classList.toggle("open");
      menuButton.setAttribute("aria-expanded", String(open));
      menuButton.setAttribute("aria-label", open ? (root.lang === "ar" ? "إغلاق القائمة" : "Close menu") : (root.lang === "ar" ? "فتح القائمة" : "Open menu"));
    });
    navigation.querySelectorAll("a").forEach((link) => {
      link.addEventListener("click", () => {
        navigation.classList.remove("open");
        menuButton.setAttribute("aria-expanded", "false");
      });
    });
    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && navigation.classList.contains("open")) {
        navigation.classList.remove("open");
        menuButton.setAttribute("aria-expanded", "false");
        menuButton.focus();
      }
    });
  }

  function updateProgress() {
    if (!progress) return;
    const max = document.documentElement.scrollHeight - window.innerHeight;
    const amount = max > 0 ? Math.min(100, Math.max(0, window.scrollY / max * 100)) : 0;
    progress.style.width = amount + "%";
  }
  window.addEventListener("scroll", updateProgress, { passive: true });
  updateProgress();

  const revealItems = document.querySelectorAll(".reveal");
  if ("IntersectionObserver" in window && !reducedMotion) {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add("is-visible");
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12, rootMargin: "0px 0px -28px 0px" });
    revealItems.forEach((item) => observer.observe(item));
  } else {
    revealItems.forEach((item) => item.classList.add("is-visible"));
  }

  const missionTabs = [...document.querySelectorAll("[data-mission-tab]")];
  const missionPanels = [...document.querySelectorAll("[data-mission-panel]")];
  function selectMission(id, moveFocus) {
    missionTabs.forEach((tab) => {
      const selected = tab.dataset.missionTab === id;
      tab.setAttribute("aria-selected", String(selected));
      tab.tabIndex = selected ? 0 : -1;
      if (selected && moveFocus) tab.focus();
    });
    missionPanels.forEach((panel) => {
      const selected = panel.dataset.missionPanel === id;
      panel.hidden = !selected;
    });
  }
  missionTabs.forEach((tab, index) => {
    tab.addEventListener("click", () => selectMission(tab.dataset.missionTab, false));
    tab.addEventListener("keydown", (event) => {
      if (!["ArrowDown", "ArrowUp", "ArrowRight", "ArrowLeft", "Home", "End"].includes(event.key)) return;
      event.preventDefault();
      let next = index;
      if (event.key === "Home") next = 0;
      else if (event.key === "End") next = missionTabs.length - 1;
      else if (event.key === "ArrowDown" || event.key === "ArrowRight") next = (index + 1) % missionTabs.length;
      else next = (index - 1 + missionTabs.length) % missionTabs.length;
      selectMission(missionTabs[next].dataset.missionTab, true);
    });
  });
  if (missionTabs.length) selectMission(missionTabs[0].dataset.missionTab, false);

  const faqSearch = document.querySelector("[data-faq-search]");
  const faqItems = [...document.querySelectorAll("[data-faq-item]")];
  const faqEmpty = document.querySelector("[data-faq-empty]");
  if (faqSearch && faqItems.length) {
    const filterFaq = () => {
      const term = faqSearch.value.trim().toLocaleLowerCase();
      let visible = 0;
      faqItems.forEach((item) => {
        const match = !term || item.textContent.toLocaleLowerCase().includes(term);
        item.hidden = !match;
        if (match) visible++;
      });
      if (faqEmpty) faqEmpty.hidden = visible !== 0;
    };
    faqSearch.addEventListener("input", filterFaq);
    filterFaq();
  }

  document.querySelectorAll("[data-copy]").forEach((button) => {
    button.addEventListener("click", async () => {
      const value = button.getAttribute("data-copy");
      if (!value || !navigator.clipboard) return;
      const original = button.textContent;
      try {
        await navigator.clipboard.writeText(value);
        button.textContent = root.lang === "ar" ? "تم النسخ" : "Copied";
        window.setTimeout(() => { button.textContent = original; }, 1500);
      } catch (_) {
        button.textContent = root.lang === "ar" ? "تعذر النسخ" : "Copy unavailable";
      }
    });
  });
  document.querySelectorAll("[data-share-site]").forEach((button) => {
    button.addEventListener("click", async () => {
      const status = document.querySelector("[data-share-status]");
      const shareData = {
        title: "FRONTLINE",
        text: root.lang === "ar"
          ? "تعرّف على FRONTLINE — لعبة استراتيجية آنية ثلاثية الأبعاد. نسخة Android التجريبية متاحة."
          : "Discover FRONTLINE — an original 3D real-time strategy game. Android preview available.",
        url: window.location.href.split("#")[0]
      };
      try {
        if (navigator.share) {
          await navigator.share(shareData);
          if (status) status.textContent = root.lang === "ar" ? "تم فتح قائمة المشاركة." : "Share sheet opened.";
        } else if (navigator.clipboard && navigator.clipboard.writeText) {
          await navigator.clipboard.writeText(shareData.url);
          if (status) status.textContent = root.lang === "ar" ? "تم نسخ رابط الموقع." : "Website link copied.";
        } else {
          if (status) status.textContent = root.lang === "ar" ? "انسخ رابط الصفحة من شريط العنوان." : "Copy the page address from your browser.";
        }
      } catch (error) {
        if (error && error.name === "AbortError") return;
        if (status) status.textContent = root.lang === "ar" ? "تعذرت المشاركة من هذا المتصفح." : "Sharing is unavailable in this browser.";
      }
    });
  });

})();