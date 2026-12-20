(() => {
  const transitionDurationMs = 100;

  const iframe = document.getElementById('link-preview-iframe');
  const tooltipWrapper = document.getElementById('tooltip-wrapper');
  const tooltipContent = document.getElementById('tooltip-content');

  if (!iframe || !tooltipWrapper || !tooltipContent) {
    return;
  }

  let opacityTimeout;
  let contentTimeout;
  let activeLink = null;
  const linkHistories = {};

  function cancelHide() {
    clearTimeout(opacityTimeout);
    clearTimeout(contentTimeout);
  }

  function hideTooltip() {
    opacityTimeout = setTimeout(() => {
      tooltipWrapper.style.opacity = '0';
      contentTimeout = setTimeout(() => {
        tooltipContent.innerHTML = '';
        tooltipWrapper.style.display = 'none';
      }, transitionDurationMs + 1);
    }, transitionDurationMs);
  }

  function positionTooltip(elem) {
    const rects = elem.getClientRects();
    const elemProps = rects[rects.length - 1];
    if (!elemProps) {
      return;
    }

    const scrollTop = window.pageYOffset || document.documentElement.scrollTop;
    const tooltipWidth = tooltipWrapper.offsetWidth;
    const tooltipHeight = tooltipWrapper.offsetHeight;

    let left = elemProps.left - tooltipWidth / 2 + elemProps.width / 2;
    if (elemProps.left + elemProps.width / 2 < tooltipWidth / 2) {
      left = 10;
    } else if (document.body.clientWidth - elemProps.left - elemProps.width / 2 < tooltipWidth / 2) {
      left = document.body.clientWidth - tooltipWidth - 20;
    }
    tooltipWrapper.style.left = `${left}px`;

    if (window.innerHeight - elemProps.top < tooltipHeight) {
      tooltipWrapper.style.top = `${elemProps.top + scrollTop - tooltipHeight - 10}px`;
    } else {
      tooltipWrapper.style.top = `${elemProps.top + scrollTop + 35}px`;
    }
  }

  function renderTooltip(html, elem) {
    tooltipContent.innerHTML = html;
    tooltipWrapper.style.display = 'block';
    positionTooltip(elem);
    setTimeout(() => {
      tooltipWrapper.style.opacity = '1';
    }, 1);
  }

  function showTooltip(event) {
    const link = event.currentTarget;
    activeLink = link;

    if (link.host !== window.location.host) {
      return;
    }

    if (linkHistories[link.href]) {
      renderTooltip(linkHistories[link.href], link);
      return;
    }

    iframe.onload = () => {
      const doc = iframe.contentWindow && iframe.contentWindow.document;
      if (!doc) {
        return;
      }

      const titleEl = doc.querySelector('h1');
      const contentEl = doc.querySelector('.content');
      if (!titleEl || !contentEl) {
        return;
      }

      const contentClone = contentEl.cloneNode(true);
      contentClone.querySelectorAll('.hide-in-preview').forEach((el) => el.remove());

      const html = `<div class="tooltip-title">${titleEl.innerHTML}</div>${contentClone.innerHTML}`;
      linkHistories[link.href] = html;

      if (activeLink === link) {
        renderTooltip(html, link);
      }
    };
    iframe.src = link.href;
  }

  function setupListeners(linkElement) {
    const onLeave = () => {
      if (activeLink === linkElement) {
        activeLink = null;
      }
      hideTooltip();
    };

    linkElement.addEventListener('mouseleave', onLeave);
    linkElement.addEventListener('touchend', onLeave);
    linkElement.addEventListener('mouseenter', (event) => {
      cancelHide();
      showTooltip(event);
    });
  }

  tooltipWrapper.addEventListener('mouseleave', hideTooltip);
  tooltipWrapper.addEventListener('touchend', hideTooltip);
  tooltipWrapper.addEventListener('mouseenter', cancelHide);

  if (window.matchMedia('(any-hover: hover)').matches) {
    const wrapperSelector = tooltipWrapper.dataset.wrapperSelector;
    const selector = wrapperSelector ? `${wrapperSelector} .internal-link` : '.internal-link';
    document.querySelectorAll(selector).forEach(setupListeners);
  }
})();
