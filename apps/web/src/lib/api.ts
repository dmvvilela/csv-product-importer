import axios from 'axios'

export const api = axios.create({
  baseURL: process.env.NEXT_PUBLIC_API_URL ?? 'http://localhost:3001/api',
})

export interface Product {
  id: number
  name: string
  price: number
  expiration: string
  exchangeRates: Record<string, number>
  uploadedAt: string
}

export interface ProductsResponse {
  data: Product[]
  pagination: {
    total: number
    page: number
    limit: number
    totalPages: number
  }
}

export interface ProductsQuery {
  search?: string
  sortBy?: 'name' | 'price' | 'expiration' | 'uploadedAt'
  sortOrder?: 'asc' | 'desc'
  page?: number
  limit?: number
}

export interface UploadJobStatus {
  jobId: string
  filename: string
  status: 'pending' | 'processing' | 'completed' | 'failed'
  totalRows: number | null
  processedRows: number
  skippedRows: number
  progress: number
  errorMessage: string | null
  createdAt: string
  completedAt: string | null
}

export const uploadCsv = async (
  file: File,
  onProgress: (percent: number) => void,
): Promise<{ jobId: string; message: string }> => {
  const formData = new FormData()
  formData.append('file', file)

  const response = await api.post('/uploads', formData, {
    headers: { 'Content-Type': 'multipart/form-data' },
    onUploadProgress: (e) => {
      if (e.total) {
        onProgress(Math.round((e.loaded / e.total) * 100))
      }
    },
  })

  return response.data
}

export const getJobStatus = async (jobId: string): Promise<UploadJobStatus> => {
  const response = await api.get(`/uploads/${jobId}/status`)
  return response.data
}

export const getProducts = async (query: ProductsQuery): Promise<ProductsResponse> => {
  const response = await api.get('/products', { params: query })
  return response.data
}

export const resetProducts = async (): Promise<void> => {
  await api.delete('/products')
}
