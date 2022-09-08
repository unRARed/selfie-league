export default class Bridge {
  static sayHello() {
    document.body.innerHTML = "<h1>Hello!</h1>"
  }

  static showMenu(identifier) {
    console.log(identifier);
    let target = document.
      querySelector(`.c-menu__sub-menu#turbo-menu--${identifier}`);
    let allMenus = document.querySelectorAll(".c-menu__sub-menu");
    if (allMenus.length) {
      Array.from(allMenus).forEach((element,index) => {
        element.style.display = "none";
      });
    }

    if (!target) { return; }
    target.style.display = "block";

    //TODO: handle toggle / closing menus
  }
}
