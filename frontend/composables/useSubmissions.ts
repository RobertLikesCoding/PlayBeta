import type {
  CreateSubmissionResponse,
  GetSubmissionResponse,
  GetSubmissionsListResponse,
  SubmissionStatus,
} from '~/types/Submission'

export function useSubmission(s_id: string) {
  const { token } = useAuth()

  const { data, pending, error, refresh } = useAsyncData(
    `submission-${s_id}`,
    async () => {
      if (!token.value) return null

      const response = await $fetch<GetSubmissionResponse>(
        `/api/v1/submissions/${s_id}`,
        {
          baseURL: useRuntimeConfig().public.apiBase,
          headers: {
            Authorization: `Bearer ${token.value}`,
          },
        },
      )

      if ('errors' in response) {
        console.error(response.errors.join(', '))
        throw new Error(response.errors.join(', '))
      }

      return response.data
    },
  )

  return {
    data,
    pending,
    error,
    refresh,
  }
}

export const useSubmissionsList = () => {
  const { token } = useAuth()
  const toast = useToast()

  const { data, pending, error } = useAsyncData('submissions', async () => {
    if (!token.value) throw new Error('No auth token')

    const response = await $fetch<GetSubmissionsListResponse>(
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
        description: 'Failed to load your submissions.',
        color: 'error',
        icon: 'i-lucide-x-circle',
      })
      throw new Error(response.errors.join(', '))
    }

    return response.data
  })

  return { data, pending, error }
}

interface CreateSubmissionPayload {
  submission: {
    title?: string
    description?: string
    genre_ids?: number[]
    platform_ids?: number[]
    demo_url?: string
    version?: string
    status?: SubmissionStatus
  }
}

export function useSubmissionSave() {
  const { token } = useAuth()
  const isLoading = ref(false)

  async function saveSubmission({
    requestPath,
    payload,
    method,
  }: {
    requestPath: string
    payload: CreateSubmissionPayload
    method: 'POST' | 'PATCH'
  }) {
    isLoading.value = true
    try {
      const response = await $fetch<CreateSubmissionResponse>(requestPath, {
        baseURL: useRuntimeConfig().public.apiBase,
        method: method,
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token.value}`,
        },
        body: payload,
      })

      return {
        response,
      }
    } finally {
      isLoading.value = false
    }
  }

  return {
    saveSubmission,
    isLoading,
  }
}
