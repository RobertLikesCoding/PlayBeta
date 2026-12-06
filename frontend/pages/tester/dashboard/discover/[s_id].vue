<script setup lang="ts">
  import BackButton from '~/components/common/BackButton.vue'

  definePageMeta({
    layout: 'dashboard-tester',
  })

  const route = useRoute()
  const s_id = route.params.s_id as string
  const { data: demo, pending, error } = useDemo(s_id)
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
