<script setup lang="ts">
  import { UTable } from '#components'
  import type { TableColumn, TableRow } from '@nuxt/ui'
  import type { ApiResponse } from '~/types/Api'
  import type { Genre, Platform } from '~/types/misc'
  import type { Submission } from '~/types/Submission'

  const toast = useToast()
  const { token } = useAuth()

  type Demo = Pick<
    Submission,
    's_id' | 'title' | 'version' | 'genres' | 'platforms'
  >
  export type GetDemosListResponse = ApiResponse<Demo[]>

  const {
    data: demos,
    pending: loadingDemos,
    error,
    refresh,
  } = useAsyncData('openBetas', async () => {
    const response = await $fetch<GetDemosListResponse>('/api/v1/demos', {
      baseURL: useRuntimeConfig().public.apiBase,
      headers: {
        Authorization: `Bearer ${token.value}`,
      },
    })

    if ('errors' in response) {
      toast.add({
        title: 'Error',
        description: 'Failed to load available demos. Please reload the page',
        color: 'error',
        icon: 'i-lucide-x-circle',
      })
      throw new Error(response.errors.join(', '))
    }

    return response.data
  })

  const columns: TableColumn<Demo>[] = [
    {
      accessorKey: 'cover',
      header: '',
      minSize: 500,
      maxSize: 500,
      size: 500,
      cell: ({ row }) => row.getValue('cover'),
    },
    {
      accessorKey: 'title',
      header: 'Title',
      cell: ({ row }) => row.getValue('title'),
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
    },
    {
      accessorKey: 'version',
      header: 'Version',
      cell: ({ row }) => row.getValue('version'),
    },
  ]

  async function onSelect(e: Event, row: TableRow<Demo>) {
    const submission_id = row.original.s_id

    await navigateTo(`/tester/submissions/${submission_id}`)
  }

  function convertToNameList(genres: Genre[] | Platform[]) {
    const genreNames = genres.map((g) => g.name)
    return genreNames.join(', ')
  }
</script>

<template>
  <section>
    <h2 class="text-2xl">Open Demos</h2>

    <UTable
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

<style lang="scss" scoped></style>
