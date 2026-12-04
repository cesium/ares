export const HeaderScroll = {
  mounted() { this.markCurrent(); },
  updated() { this.markCurrent(); },
  markCurrent() {
    for (const a of document.querySelectorAll('nav a')) {
      if (a.origin === location.origin && a.pathname === location.pathname) a.setAttribute('aria-current', 'page');
    }
  }
};
