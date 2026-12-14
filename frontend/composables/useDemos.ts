import type { ApiResponse } from '~/types/Api'
import type { GetSubmissionResponse } from '~/types/Submission'
import type { Genre, Platform } from '~/types/misc'

export interface Demo {
  s_id: string
  title: string
  version: string
  genres: Genre[]
  platforms: Platform[]
}

type GetDemosListResponse = ApiResponse<Demo[]>

export const useDemosList = () => {
  const { token } = useAuth()
  const toast = useToast()

  const { data, pending, error, refresh } = useAsyncData(
    'openDemos',
    async () => {
      if (!token.value) throw new Error('No auth token')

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
    },
  )

  return { data, pending, error, refresh }
}

export const useDemo = (s_id: string) => {
  const { token } = useAuth()

  const { data, pending, error, refresh } = useAsyncData(
    `demo-${s_id}`,
    async () => {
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
    },
  )

  return { data, pending, error, refresh }
}
