export function showLogoutNotice() {
  const dialog = document.querySelector<HTMLDialogElement>('#logged-out')
  if (!dialog || dialog.matches(':modal')) return

  // Turbo's copy of a page can include an open dialog that no longer covers the page.
  dialog.removeAttribute('open')
  dialog.showModal()
  // Escape would close it, but the page underneath no longer works.
  dialog.addEventListener('close', showLogoutNotice, { once: true })
}

// Lobbies refresh when someone goes offline. Here that is this user, and the notice would be lost.
// Stop new refreshes, and the result of one that had already started.
for (const name of ['turbo:before-visit', 'turbo:before-render']) {
  document.addEventListener(name, (event) => {
    if (document.querySelector('#logged-out:modal')) event.preventDefault()
  })
}
