<script setup lang="ts">
  import { UButton, UTable } from '#components'
  import type { TableColumn, TableRow } from '@nuxt/ui'
  import type { Genre, Platform } from '~/types/misc'
  import type { Demo } from '~/composables/useDemosList'

  definePageMeta({
    layout: 'dashboard-tester',
  })

  const { data: demos, pending: loadingDemos } = useDemosList()
  const { platformList } = await useConstants()
  const selectedPlatforms = ref(
    platformList.value.map((platform) => platform.value),
  )

  const columns: TableColumn<Demo>[] = [
    {
      accessorKey: 'title',
      cell: ({ row }) => row.getValue('title'),
      enableSorting: true,
      header: ({ column }) => {
        const isSorted = column.getIsSorted()

        return h(UButton, {
          color: 'neutral',
          variant: 'ghost',
          label: 'Title',
          icon: isSorted
            ? isSorted === 'asc'
              ? 'i-lucide-arrow-up-narrow-wide'
              : 'i-lucide-arrow-down-wide-narrow'
            : 'i-lucide-arrow-up-down',
          class: '-mx-2.5',
          onClick: () => column.toggleSorting(column.getIsSorted() === 'asc'),
        })
      },
    },
    {
      accessorKey: 'genres',
      header: 'Genre',
      cell: ({ row }) => convertToNameList(row.getValue('genres')),
    },
    {
      accessorKey: 'platforms',
      header: 'Platforms',
      cell: ({ row }) => convertToNameList(row.getValue('platforms')),
      filterFn: (row, columnId, filterValue: string[]) => {
        if (filterValue.length === 0) return true

        const platforms = row.getValue<Platform[]>(columnId)
        return platforms.some((platform) =>
          filterValue.includes(String(platform.id)),
        )
      },
    },
    {
      accessorKey: 'version',
      header: 'Version',
      cell: ({ row }) => row.getValue('version'),
    },
  ]

  const columnFilters = ref([
    {
      id: 'platforms',
      value: [...selectedPlatforms.value],
    },
  ])

  async function onSelect(e: Event, row: TableRow<Demo>) {
    const submission_id = row.original.s_id

    await navigateTo(`/tester/submissions/${submission_id}`)
  }

  function convertToNameList(genres: Genre[] | Platform[]) {
    const genreNames = genres.map((g) => g.name)
    return genreNames.join(', ')
  }

  function updatePlatformFilter(platformIds: string[]) {
    columnFilters.value = [{ id: 'platforms', value: platformIds }]
  }
</script>

<template>
  <section class="flex flex-col gap-3">
    <h2 class="text-2xl">Open Demos</h2>

    <section>
      <h3 class="font-bold mb-1">Filters</h3>
      <UCheckboxGroup
        v-model="selectedPlatforms"
        :items="platformList"
        @update:model-value="updatePlatformFilter"
      >
      </UCheckboxGroup>
    </section>

    <UTable
      v-model:column-filters="columnFilters"
      :data="demos ?? []"
      class="flex-1"
      :loading="loadingDemos"
      :columns="columns"
      empty="No Submissions found."
      :ui="{ td: 'cursor-pointer' }"
      @select="onSelect"
    />
  </section>
</template>
