import Image from 'next/image'
import { CsvUploader } from '@/components/upload/csv-uploader'
import { ProductsTable } from '@/components/products/products-table'
import { ResetButton } from '@/components/products/reset-button'

export default function HomePage() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-muted/20 to-background">
      <header className="border-b bg-background/80 backdrop-blur-sm sticky top-0 z-10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-14 flex items-center gap-3">
          <Image src="/logo.png" alt="Product Importer" width={28} height={28} className="rounded-md" />
          <span className="font-semibold text-sm tracking-tight">Product Importer</span>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 space-y-10">
        <section className="space-y-1">
          <h1 className="text-2xl font-bold tracking-tight">Import Products</h1>
          <p className="text-muted-foreground text-sm">
            Upload a semicolon-delimited CSV with name, price, and expiration columns.
          </p>
        </section>

        <CsvUploader />

        <section className="space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-xl font-semibold tracking-tight">Products</h2>
            <ResetButton />
          </div>
          <ProductsTable />
        </section>
      </main>
    </div>
  )
}
