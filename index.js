const icons = ["sphere", "initials", "floppy", "desktop"];
let index = Number(localStorage.getItem("faviconIndex") || 0);

document.getElementById("favicon").href = `images/icons/${icons[index]}.ico`;
localStorage.setItem("faviconIndex", (index + 1) % icons.length); // plus one, start back at 0 based on icons length
