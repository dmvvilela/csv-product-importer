'use client'

import { useState, useCallback, useRef } from 'react'
import { useQueryClient } from '@tanstack/react-query'
import { toast } from 'sonner'
import { uploadCsv, getJobStatus, UploadJobStatus } from '@/lib/api'

type UploadState =
  | { phase: 'idle' }
  | { phase: 'uploading'; uploadProgress: number }
  | { phase: 'processing'; job: UploadJobStatus }
  | { phase: 'done'; job: UploadJobStatus }
  | { phase: 'error'; message: string }

const POLL_INTERVAL = 1500

export function useUpload() {
  const [state, setState] = useState<UploadState>({ phase: 'idle' })
  const pollRef = useRef<ReturnType<typeof setInterval> | null>(null)
  const queryClient = useQueryClient()

  const stopPolling = useCallback(() => {
    if (pollRef.current) {
      clearInterval(pollRef.current)
      pollRef.current = null
    }
  }, [])

  const pollStatus = useCallback(
    (jobId: string) => {
      pollRef.current = setInterval(async () => {
        try {
          const job = await getJobStatus(jobId)
          setState({ phase: 'processing', job })

          if (job.status === 'completed') {
            stopPolling()
            setState({ phase: 'done', job })
            toast.success(`Imported ${job.processedRows?.toLocaleString()} products!`, {
              description: job.skippedRows > 0 ? `${job.skippedRows.toLocaleString()} rows skipped` : undefined,
            })
            queryClient.invalidateQueries({ queryKey: ['products'] })
          } else if (job.status === 'failed') {
            stopPolling()
            setState({ phase: 'error', message: job.errorMessage ?? 'Processing failed' })
            toast.error('CSV processing failed', { description: job.errorMessage ?? undefined })
          }
        } catch {
          stopPolling()
          setState({ phase: 'error', message: 'Failed to fetch job status' })
        }
      }, POLL_INTERVAL)
    },
    [stopPolling, queryClient],
  )

  const upload = useCallback(
    async (file: File) => {
      setState({ phase: 'uploading', uploadProgress: 0 })

      try {
        const { jobId } = await uploadCsv(file, (pct) =>
          setState({ phase: 'uploading', uploadProgress: pct }),
        )
        setState({ phase: 'processing', job: { jobId } as UploadJobStatus })
        pollStatus(jobId)
      } catch (err: unknown) {
        const message = err instanceof Error ? err.message : 'Upload failed'
        setState({ phase: 'error', message })
        toast.error(message)
      }
    },
    [pollStatus],
  )

  const reset = useCallback(() => {
    stopPolling()
    setState({ phase: 'idle' })
  }, [stopPolling])

  return { state, upload, reset }
}
