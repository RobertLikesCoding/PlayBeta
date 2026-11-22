<script setup lang="ts">
  import { UTable } from '#components'
  import type { TableColumn, TableRow } from '@nuxt/ui'
  import type { Submission } from '~/types/Submission'

  const toast = useToast()
  const { token } = useAuth()
  const { data: submissions, pending: loadingSubmissions } =
    useSubmissionsList()

  const { data, pending, error, refresh } = useAsyncData(
    'openBetas',
    async () => {
      const response = await $fetch<GetOpenBetasListResponse>(
        '/api/v1/submissions',
        {
          baseURL: useRuntimeConfig().public.apiBase,
          headers: {
            Authorization: `Bearer ${token.value}`,
          },
        },
      )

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
    },
  )

  const columns: TableColumn<Submission>[] = [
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
      accessorKey: 'genre',
      header: 'Genre',
      cell: ({ row }) => row.getValue('version'),
    },
    {
      accessorKey: 'platforms',
      header: 'Platforms',
      cell: ({ row }) => row.getValue('version'),
    },
    {
      accessorKey: 'version',
      header: 'Version',
      cell: ({ row }) => row.getValue('version'),
    },
  ]

  async function onSelect(e: Event, row: TableRow<Submission>) {
    const submission_id = row.original.s_id

    await navigateTo(`/tester/submissions/${submission_id}`)
  }
</script>

<template>
  <section>
    <h2>Open Betas</h2>

    <UTable
      :data="submissions ?? []"
      class="flex-1"
      :loading="loadingSubmissions"
      :columns="columns"
      empty="No Submissions found."
      :ui="{ td: 'cursor-pointer' }"
      @select="onSelect"
    />
  </section>
</template>

<style lang="scss" scoped></style>
