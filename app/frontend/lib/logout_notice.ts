export function showLogoutNotice() {
  const dialog = document.querySelector<HTMLDialogElement>('#logged-out')
  if (!dialog || dialog.matches(':modal')) return

  // Turbo's copy of a page can include an open dialog that no longer covers the page.
  dialog.removeAttribute('open')
  dialog.showModal()
  // Escape would close it, but the page underneath no longer works.
  dialog.addEventListener('close', showLogoutNotice, { once: true })
}

// Pages still try to update, such as a lobby when this user goes offline, or a match page that was hidden.
// Rails would answer with a page for visitors, and the notice would be lost.
// Stop new requests, and in Turbo also the result of one that had already started.
for (const name of ['turbo:before-visit', 'turbo:before-render', 'inertia:before']) {
  document.addEventListener(name, (event) => {
    if (document.querySelector('#logged-out:modal')) event.preventDefault()
  })
}
