window.addEventListener('turbo:load', (loadEvent) => {
  (function () {
    function getTop(elem) {
      return elem.getBoundingClientRect().top;
    }
    const scroller = document.
      querySelectorAll('.b-scroller')[0];
    if (!scroller) { return; }
    let selector = scroller.dataset.selector;
    if (!selector) {
      throw 'The data-selector attribute was not set.';
    }
    let duration = scroller.dataset.seconds;
    if (!duration) { duration = 4; }
    const elems = document.querySelectorAll(selector);
    if (!elems[0]) { return; }
    let snake = Array.from(elems).
      concat(Array.from(elems).reverse());
    let cursor = 0;

    setInterval(function () {
      window.scrollTo({
        top: window.scrollY +
          Math.floor(getTop(snake[cursor])),
        left: 0,
        behavior: 'smooth'
      });
      cursor += 1;
      if (cursor === snake.length) { cursor = 0; }
    }, parseInt(duration, 10) * 1000);
  })();
});
