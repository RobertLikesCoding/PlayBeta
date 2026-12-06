<script setup lang="ts">
  import BackButton from '~/components/common/BackButton.vue'
  import type { GetSubmissionResponse } from '~/types/Submission'

  definePageMeta({
    layout: 'dashboard-tester',
  })

  const route = useRoute()
  const s_id = route.params.s_id as string
  const { token } = useAuth()

  const {
    data: demo,
    pending,
    error,
  } = await useAsyncData(`demo-${s_id}`, async () => {
    if (!token.value) throw new Error('No auth token')

    const response = await $fetch<GetSubmissionResponse>(
      `/api/v1/demos/${s_id}`,
      {
        baseURL: useRuntimeConfig().public.apiBase,
        headers: {
          Authorization: `Bearer ${token.value}`,
        },
      },
    )

    if ('errors' in response) {
      throw new Error(response.errors.join(', '))
    }

    return response.data
  })
</script>

<template>
  <div>
    <BackButton to="/tester/dashboard/discover" />
    <LoadingSpinner v-if="pending" />
    <p v-else-if="error">Unable to load demo: {{ error.message }}</p>
    <div v-else-if="demo">
      <h1>{{ demo.title }}</h1>
    </div>
    <div v-else>Demo not found</div>
  </div>
</template>
