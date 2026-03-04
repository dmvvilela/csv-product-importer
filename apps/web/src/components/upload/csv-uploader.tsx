'use client'

import { useCallback, useState } from 'react'
import { useDropzone } from 'react-dropzone'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Progress } from '@/components/ui/progress'
import { Badge } from '@/components/ui/badge'
import { useUpload } from '@/hooks/use-upload'
import { cn } from '@/lib/utils'
import { CheckCircle2, FileUp, Loader2, XCircle, UploadCloud } from 'lucide-react'

export function CsvUploader() {
  const { state, upload, reset } = useUpload()
  const [selectedFile, setSelectedFile] = useState<File | null>(null)

  const onDrop = useCallback(
    (acceptedFiles: File[]) => {
      const file = acceptedFiles[0]
      if (!file) return
      setSelectedFile(file)
      upload(file)
    },
    [upload],
  )

  const { getRootProps, getInputProps, isDragActive } = useDropzone({
    onDrop,
    accept: { 'text/csv': ['.csv'] },
    multiple: false,
    disabled: state.phase !== 'idle',
  })

  const handleReset = () => {
    setSelectedFile(null)
    reset()
  }

  return (
    <Card className="w-full max-w-xl mx-auto shadow-lg">
      <CardHeader>
        <CardTitle className="flex items-center gap-2 text-xl">
          <FileUp className="h-5 w-5 text-primary" />
          Import Products
        </CardTitle>
        <CardDescription>
          Upload a CSV file with product data. Supports files up to 200k+ rows.
        </CardDescription>
      </CardHeader>

      <CardContent className="space-y-4">
        {state.phase === 'idle' && (
          <div
            {...getRootProps()}
            className={cn(
              'border-2 border-dashed rounded-xl p-10 text-center cursor-pointer transition-all duration-200',
              'hover:border-primary/70 hover:bg-primary/5',
              isDragActive && 'border-primary bg-primary/10 scale-[1.01]',
            )}
          >
            <input {...getInputProps()} />
            <UploadCloud className="h-10 w-10 mx-auto mb-3 text-muted-foreground" />
            <p className="font-medium text-sm">
              {isDragActive ? 'Drop it here!' : 'Drag & drop a CSV file or click to browse'}
            </p>
            <p className="text-xs text-muted-foreground mt-1">Only .csv files are accepted</p>
          </div>
        )}

        {state.phase === 'uploading' && (
          <div className="space-y-3">
            <div className="flex items-center justify-between text-sm">
              <span className="flex items-center gap-2 text-muted-foreground">
                <Loader2 className="h-4 w-4 animate-spin" />
                Uploading {selectedFile?.name}
              </span>
              <span className="font-semibold tabular-nums">{state.uploadProgress}%</span>
            </div>
            <Progress value={state.uploadProgress} className="h-2" />
          </div>
        )}

        {state.phase === 'processing' && (
          <div className="space-y-3">
            <div className="flex items-center justify-between text-sm">
              <span className="flex items-center gap-2 text-muted-foreground">
                <Loader2 className="h-4 w-4 animate-spin" />
                Processing rows…
              </span>
              <Badge variant="secondary">
                {state.job.processedRows?.toLocaleString() ?? 0}
                {state.job.totalRows ? ` / ${state.job.totalRows.toLocaleString()}` : ''} rows
              </Badge>
            </div>
            <Progress value={state.job.progress ?? 5} className="h-2" />
            <p className="text-xs text-muted-foreground text-center">
              Fetching exchange rates and bulk-inserting products…
            </p>
          </div>
        )}

        {state.phase === 'done' && (
          <div className="flex flex-col items-center gap-3 py-4">
            <CheckCircle2 className="h-12 w-12 text-green-500" />
            <p className="font-semibold text-green-700 dark:text-green-400">
              {state.job.processedRows?.toLocaleString()} products imported!
            </p>
            {state.job.skippedRows > 0 && (
              <p className="text-xs text-amber-600 dark:text-amber-400 flex items-center gap-1">
                ⚠ {state.job.skippedRows.toLocaleString()} rows skipped (missing or invalid fields)
              </p>
            )}
            <p className="text-xs text-muted-foreground">{selectedFile?.name}</p>
            <Button variant="outline" size="sm" onClick={handleReset}>
              Upload another file
            </Button>
          </div>
        )}

        {state.phase === 'error' && (
          <div className="flex flex-col items-center gap-3 py-4">
            <XCircle className="h-12 w-12 text-destructive" />
            <p className="font-semibold text-destructive">Upload failed</p>
            <p className="text-xs text-muted-foreground text-center max-w-xs">{state.message}</p>
            <Button variant="outline" size="sm" onClick={handleReset}>
              Try again
            </Button>
          </div>
        )}
      </CardContent>
    </Card>
  )
}
