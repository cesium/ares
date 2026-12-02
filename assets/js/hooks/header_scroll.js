export const HeaderScroll = {
  mounted() {
    for (const a of document.querySelectorAll('nav a')) {
      if (a.origin === location.origin && a.pathname === location.pathname) a.setAttribute('aria-current', 'page');
    }
  }
};
