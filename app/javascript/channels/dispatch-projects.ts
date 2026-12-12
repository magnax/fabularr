function dispatchProgress(id: number, progress: string) {
  const elements = document.querySelectorAll(`[data-percent-id="${id}"]`);

  if (!elements) {
    return;
  }

  elements.forEach((el) => {
    el.innerHTML = progress;
  });
};


function dispatchEndProject(id: number) {
  document.querySelector(`[data-project-id="${id}"]`)?.remove();
};

export { dispatchProgress, dispatchEndProject };