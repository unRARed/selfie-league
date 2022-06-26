window.addEventListener('turbo:load', (loadEvent) => {
  const body = document.querySelectorAll('body')[0];
  const menu = body.querySelectorAll('.c-menu--mobile')[0];
  if (!menu) { return; }

  const menuGroups = menu.querySelectorAll('.c-menu__group');

  function reset () {
    menuGroups.forEach( (group) => {
      let subMenu = group.querySelectorAll(".c-menu__sub-menu")[0];
      group.classList.remove("c-menu__group--open");
      subMenu.style.display = "none";
    });
  }

  menuGroups.forEach( (group) => {
    let subMenu = group.querySelectorAll(".c-menu__sub-menu")[0];
    group.addEventListener('click', (clickEvent, elem) => {
      let groupClicked = clickEvent.target.closest('.c-menu__group');
      reset();
      if (!groupClicked) { return; }

      // Show the content for the group clicked on
      let subMenu = group.querySelectorAll(".c-menu__sub-menu")[0];
      subMenu.style.display = "block";
      group.classList.add("c-menu__group--open");
    });
  });

  // Ensure clicking away closes menus
  body.addEventListener('click', (clickEvent, elem) => {
    let groupClicked = clickEvent.target.closest('.c-menu__group');
    console.log(groupClicked);
    if (groupClicked) { return; }

    reset();
  });
})
