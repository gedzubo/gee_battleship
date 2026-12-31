import { enableAutoUnmount, mount } from '@vue/test-utils'
import { afterEach, expect, test } from 'vitest'
import FleetPlacement from '~/components/FleetPlacement.vue'
import { fleet } from '../fleet'

enableAutoUnmount(afterEach)

const rows = [...'ABCDEFGHIJ']
const columns = rows.map((_, index) => index + 1)

function mountPlacement() {
  const page = mount(FleetPlacement, { props: { rows, columns, fleet, sending: false } })
  return {
    page,
    click: (test: string) => page.get(`[data-test="${test}"]`).trigger('click'),
    clickCell: (name: string) => page.get(`[aria-label^="${name}"]`).trigger('click'),
    press: async (key: string) => {
      window.dispatchEvent(new KeyboardEvent('keydown', { key }))
      await page.vm.$nextTick()
    },
    covered: () =>
      page
        .findAll('button[aria-label*=", "]')
        .map((cell) => cell.attributes('aria-label')?.split(', ')[0]),
  }
}

test('places a ship by clicking it and then a cell', async () => {
  const { page, click, clickCell, covered } = mountPlacement()

  await click('pick-cruiser')
  await clickCell('B2')

  expect(covered()).toEqual(['B2', 'B3', 'B4'])
  expect(page.get('[data-test="pick-cruiser"]').text()).toContain('Placed')
})

test('rotates with the button and with R', async () => {
  const { click, clickCell, covered, press } = mountPlacement()

  await click('pick-destroyer')
  await press('r')
  await clickCell('B2')
  expect(covered()).toEqual(['B2', 'C2'])

  await clickCell('B2')
  await click('rotate')
  expect(covered()).toEqual(['B2', 'B3'])
})

test('shows whether the ship fits, and says so', async () => {
  const { page, click } = mountPlacement()
  await click('pick-destroyer')

  await page.get('[aria-label="A1"]').trigger('pointerenter')
  expect(page.findAll('[data-test="fits"]')).toHaveLength(2)

  await page.get('[aria-label="A10"]').trigger('pointerenter')
  expect(page.findAll('[data-test="does-not-fit"]')).toHaveLength(1)
  expect(page.get('[role="status"]').text()).toBe("The Destroyer doesn't fit there.")
})

test('lets go with Escape', async () => {
  const { click, clickCell, covered, press } = mountPlacement()

  await click('pick-destroyer')
  await press('Escape')
  await clickCell('B2')

  expect(covered()).toEqual([])
})

test('removes a placed ship', async () => {
  const { page, click, clickCell, covered } = mountPlacement()
  expect(page.get('[data-test="remove"]').attributes()).toHaveProperty('disabled')

  await click('pick-destroyer')
  await clickCell('B2')
  await clickCell('B2')
  await click('remove')

  expect(covered()).toEqual([])
})

test('places the whole fleet at random, and lets it be moved', async () => {
  const { page, click, clickCell, covered } = mountPlacement()
  await click('pick-destroyer')
  await clickCell('B2')
  await click('pick-destroyer')

  await click('random')
  expect(covered()).toHaveLength(17)
  expect(page.get('[role="status"]').text()).toContain('All ships are placed')
  expect(page.find('[aria-pressed="true"]').exists()).toBe(false)

  await click('pick-destroyer')
  await click('remove')
  expect(covered()).toHaveLength(15)
})

test('can get ready once every ship is placed, but not while sending', async () => {
  const { page, click } = mountPlacement()
  const ready = page.get<HTMLButtonElement>('[data-test="ready"]')
  expect(ready.element.disabled).toBe(true)

  await click('random')
  expect(ready.element.disabled).toBe(false)
  await click('ready')
  expect(page.emitted('ready')?.[0]?.[0]).toHaveLength(5)

  await page.setProps({ sending: true })
  expect(ready.element.disabled).toBe(true)
})
