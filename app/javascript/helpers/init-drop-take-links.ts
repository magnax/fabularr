function initDropLinks() {
  try {
    document.querySelectorAll<HTMLAnchorElement>('.drop-resource-link').forEach((el) => {
      el.addEventListener("click", async (event) => {
        event.preventDefault();

        const parent = el.parentElement
        const resourceId = el.dataset.resourceId;
        const nameClass = `name-resource-${resourceId}`

        if (parent?.querySelector(`.${nameClass}`)) {
          parent?.querySelector(`.${nameClass}`)?.remove();
          return;
        }

        if (!resourceId) {
          console.log("NO resource ID!!");
          return;
        }

        try {
          const response = await fetch(`/api/inventory_objects/${resourceId}`);
          if (!response.ok) throw new Error("Network response was not ok");

          const data = await response.json();

          document.querySelectorAll('.name-info').forEach((el) => {
            el.remove();
          });

          const div = document.createElement('div');
          div.classList.add('name-info');
          div.classList.add(nameClass);
          div.innerHTML = data.content;

          parent?.append(div);

        } catch (error) {
          throw new Error('cannot fetch!');
        }
      })
    })
  } catch (error) {
    console.error("Cannot init links");
  }
}

function initTakeLinks() {
  try {
    document.querySelectorAll<HTMLAnchorElement>('.take-resource-link').forEach((el) => {
      el.addEventListener("click", async (event) => {
        event.preventDefault();

        const parent = el.parentElement
        const resourceId = el.dataset.resourceId;
        const nameClass = `name-resource-${resourceId}`

        if (parent?.querySelector(`.${nameClass}`)) {
          parent?.querySelector(`.${nameClass}`)?.remove();
          return;
        }

        if (!resourceId) {
          console.log("NO resource ID!!");
          return;
        }

        try {
          const response = await fetch(`/api/location_objects/${resourceId}`);
          if (!response.ok) throw new Error("Network response was not ok");

          const data = await response.json();

          document.querySelectorAll('.name-info').forEach((el) => {
            el.remove();
          });

          const div = document.createElement('div');
          div.classList.add('name-info');
          div.classList.add(nameClass);
          div.innerHTML = data.content;

          parent?.append(div);

        } catch (error) {
          throw new Error('cannot fetch!');
        }
      })
    })
  } catch (error) {
    console.error("Cannot init links");
  }
}

export { initDropLinks, initTakeLinks };