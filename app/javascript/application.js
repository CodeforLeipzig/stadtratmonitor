import * as bootstrap from "bootstrap"
import * as Turbo from "@hotwired/turbo"

// Facet <select> elements contain their full option list server-side. This
// enhancement adds a filter field in front of each of them so that large
// lists (e.g. originators) can be narrowed down by typing. Without JS the
// plain select keeps working.
function enhanceFacetSelects() {
  document.querySelectorAll('select[data-facet-filter]').forEach((select) => {
    if (select.dataset.filterEnhanced) return
    select.dataset.filterEnhanced = 'true'

    const allOptions = Array.from(select.options, (option) => option.cloneNode(true))
    const filter = document.createElement('input')
    filter.type = 'search'
    filter.placeholder = 'Filtern …'
    filter.setAttribute('aria-label', 'Einträge filtern')
    filter.className = 'form-control form-control-sm mb-1'
    select.before(filter)

    filter.addEventListener('input', () => {
      const term = filter.value.trim().toLowerCase()
      const current = select.value
      const visible = allOptions.filter((option) =>
        option.textContent.toLowerCase().includes(term))

      select.options.length = 0
      visible.forEach((option) => select.add(option.cloneNode(true)))

      // keep the active filter value selectable even if it does not match
      if (current && select.value !== current) {
        const selected = allOptions.find((option) => option.value === current)
        if (selected) {
          selected.selected = true
          select.add(selected.cloneNode(true), 0)
        }
      }
      select.value = current
    })
  })
}

document.addEventListener('turbo:load', enhanceFacetSelects)
enhanceFacetSelects()
