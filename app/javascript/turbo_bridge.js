export default class Bridge {
  static sayHello() {
    document.body.innerHTML = "<h1>Hello!</h1>"
  }

  static showMenu(identifier) {
    let menu = document.querySelector(".c-menu--turbo");
    let subMenus = Array.
      from(menu.querySelectorAll(".c-menu__sub-menu"));
    let target = document.
      querySelector(`.c-menu__sub-menu#turbo-menu--${identifier}`);

    function hideMenu() {
      menu.animate(
        [
          { transform: "translateX(0px)" },
          { transform: "translateX(-500px)" }
        ],
        { duration: 500 }
      );
      menu.style.transform = "translateX(-500px)";

      setTimeout(function() {
        subMenus.forEach((element, index) => {
          element.style.display = "none";
          element.dataset.menuIsOpen = false;
        });
      }, 500);
    }

    function showMenu() {
      if (!target) { return; }

      target.style.display = "block";
      target.dataset.menuIsOpen = true;
      menu.animate(
        [
          { transform: "translateX(-500px)" },
          { transform: "translateX(0px)" }
        ],
        { duration: 500 }
      );
      menu.style.transform = "translateX(0px)";
    }

    function isMenuOpen() {
      for (let i = 0; i < subMenus.length; i++) {
        if (subMenus[i].dataset.menuIsOpen === "true") {
          return true;
        }
      }
      return false;
    }

    function isTargetOpen() {
      for (let i = 0; i < subMenus.length; i++) {
        if (subMenus[i].dataset.menuIsOpen === "true") {
          if (subMenus[i] === target) { return true; }
        }
      }
      return false;
    }

    // don't do anything if the
    // target menu is already open
    if (isTargetOpen()) { return; }

    // animate "closing" the menu first
    // if one is already open
    if (isMenuOpen()) {
      hideMenu();
      setTimeout(function() { showMenu(); }, 500);
    }
    else {
      showMenu();
    }
  }
}
