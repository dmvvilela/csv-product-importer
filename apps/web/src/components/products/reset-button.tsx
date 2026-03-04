'use client'

import { useState } from 'react'
import { useQueryClient } from '@tanstack/react-query'
import { Button } from '@/components/ui/button'
import { resetProducts } from '@/lib/api'
import { Trash2, Loader2 } from 'lucide-react'

export function ResetButton() {
  const queryClient = useQueryClient()
  const [loading, setLoading] = useState(false)

  const handleReset = async () => {
    if (!confirm('Delete all products? This cannot be undone.')) return
    setLoading(true)
    try {
      await resetProducts()
      await queryClient.invalidateQueries({ queryKey: ['products'] })
    } finally {
      setLoading(false)
    }
  }

  return (
    <Button
      variant="outline"
      size="sm"
      onClick={() => void handleReset()}
      disabled={loading}
      className="text-destructive border-destructive/40 hover:bg-destructive/10 hover:text-destructive"
    >
      {loading ? (
        <Loader2 className="h-4 w-4 animate-spin" />
      ) : (
        <Trash2 className="h-4 w-4" />
      )}
      Reset DB
    </Button>
  )
}
