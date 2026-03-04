'use client'

import { useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import {
  useReactTable,
  getCoreRowModel,
  flexRender,
  createColumnHelper,
  SortingState,
} from '@tanstack/react-table'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import { Input } from '@/components/ui/input'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { getProducts, Product, ProductsQuery } from '@/lib/api'
import { ArrowUpDown, ArrowUp, ArrowDown, ChevronLeft, ChevronRight, Loader2 } from 'lucide-react'
import { useDebounce } from '@/hooks/use-debounce'

const CURRENCIES = ['eur', 'gbp', 'jpy', 'cad', 'aud', 'chf', 'brl']
const columnHelper = createColumnHelper<Product>()

const columns = [
  columnHelper.accessor('name', {
    header: 'Product Name',
    cell: (info) => <span className="font-medium">{info.getValue()}</span>,
  }),
  columnHelper.accessor('price', {
    header: 'Price (USD)',
    cell: (info) => (
      <span className="tabular-nums font-mono">
        ${info.getValue().toLocaleString('en-US', { minimumFractionDigits: 2 })}
      </span>
    ),
  }),
  columnHelper.accessor('expiration', {
    header: 'Expiration',
    cell: (info) => (
      <span className="tabular-nums text-muted-foreground">{info.getValue()}</span>
    ),
  }),
  ...CURRENCIES.map((currency) =>
    columnHelper.accessor(
      (row) => row.exchangeRates?.[currency],
      {
        id: `rate_${currency}`,
        header: currency.toUpperCase(),
        cell: (info) => {
          const val = info.getValue()
          const price = info.row.original.price
          if (val == null) return <span className="text-muted-foreground">—</span>
          return (
            <span className="tabular-nums font-mono text-xs">
              {(price * val).toLocaleString('en-US', { maximumFractionDigits: 2 })}
            </span>
          )
        },
      },
    ),
  ),
  columnHelper.accessor('uploadedAt', {
    header: 'Uploaded',
    cell: (info) => (
      <span className="text-xs text-muted-foreground">
        {new Date(info.getValue()).toLocaleDateString()}
      </span>
    ),
  }),
]

export function ProductsTable() {
  const [search, setSearch] = useState('')
  const [sorting, setSorting] = useState<SortingState>([])
  const [page, setPage] = useState(1)
  const [limit] = useState(20)
  const debouncedSearch = useDebounce(search, 400)

  const query: ProductsQuery = {
    search: debouncedSearch || undefined,
    sortBy: sorting[0]?.id as ProductsQuery['sortBy'],
    sortOrder: sorting[0]?.desc ? 'desc' : 'asc',
    page,
    limit,
  }

  const { data, isLoading, isFetching } = useQuery({
    queryKey: ['products', query],
    queryFn: () => getProducts(query),
    placeholderData: (prev) => prev,
  })

  const table = useReactTable({
    data: data?.data ?? [],
    columns,
    state: { sorting },
    onSortingChange: (updater) => {
      setSorting(updater)
      setPage(1)
    },
    manualSorting: true,
    manualPagination: true,
    pageCount: data?.pagination.totalPages ?? 0,
    getCoreRowModel: getCoreRowModel(),
  })

  return (
    <div className="space-y-4">
      <div className="flex items-center gap-3">
        <Input
          placeholder="Search products…"
          value={search}
          onChange={(e) => {
            setSearch(e.target.value)
            setPage(1)
          }}
          className="max-w-xs"
        />
        {isFetching && <Loader2 className="h-4 w-4 animate-spin text-muted-foreground" />}
        {data && data.pagination.total > 0 && (
          <span className="ml-auto text-sm text-muted-foreground">
            {(() => {
              const from = (data.pagination.page - 1) * data.pagination.limit + 1
              const to = Math.min(from + data.pagination.limit - 1, data.pagination.total)
              return `Showing ${from.toLocaleString()}–${to.toLocaleString()} of ${data.pagination.total.toLocaleString()} products`
            })()}
          </span>
        )}
      </div>

      <div className="rounded-xl border overflow-hidden">
        <Table>
          <TableHeader>
            {table.getHeaderGroups().map((headerGroup) => (
              <TableRow key={headerGroup.id} className="bg-muted/40">
                {headerGroup.headers.map((header) => {
                  const isSortable = ['name', 'price', 'expiration'].includes(header.id)
                  const sorted = header.column.getIsSorted()

                  return (
                    <TableHead key={header.id}>
                      {isSortable ? (
                        <button
                          className="flex items-center gap-1 hover:text-foreground transition-colors"
                          onClick={() => header.column.toggleSorting()}
                        >
                          {flexRender(header.column.columnDef.header, header.getContext())}
                          {sorted === 'asc' ? (
                            <ArrowUp className="h-3 w-3" />
                          ) : sorted === 'desc' ? (
                            <ArrowDown className="h-3 w-3" />
                          ) : (
                            <ArrowUpDown className="h-3 w-3 opacity-40" />
                          )}
                        </button>
                      ) : (
                        flexRender(header.column.columnDef.header, header.getContext())
                      )}
                    </TableHead>
                  )
                })}
              </TableRow>
            ))}
          </TableHeader>

          <TableBody>
            {isLoading ? (
              Array.from({ length: 8 }).map((_, i) => (
                <TableRow key={i}>
                  {columns.map((_, j) => (
                    <TableCell key={j}>
                      <div className="h-4 bg-muted rounded animate-pulse" />
                    </TableCell>
                  ))}
                </TableRow>
              ))
            ) : table.getRowModel().rows.length === 0 ? (
              <TableRow>
                <TableCell colSpan={columns.length} className="text-center py-12 text-muted-foreground">
                  No products found. Upload a CSV to get started.
                </TableCell>
              </TableRow>
            ) : (
              table.getRowModel().rows.map((row) => (
                <TableRow key={row.id} className="hover:bg-muted/30 transition-colors">
                  {row.getVisibleCells().map((cell) => (
                    <TableCell key={cell.id}>
                      {flexRender(cell.column.columnDef.cell, cell.getContext())}
                    </TableCell>
                  ))}
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      {data && data.pagination.totalPages > 1 && (
        <div className="flex items-center justify-between">
          <span className="text-sm text-muted-foreground">
            Page {data.pagination.page} of {data.pagination.totalPages}
          </span>
          <div className="flex gap-2">
            <Button
              variant="outline"
              size="sm"
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              disabled={page === 1}
            >
              <ChevronLeft className="h-4 w-4" />
              Previous
            </Button>
            <Button
              variant="outline"
              size="sm"
              onClick={() => setPage((p) => Math.min(data.pagination.totalPages, p + 1))}
              disabled={page === data.pagination.totalPages}
            >
              Next
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        </div>
      )}
    </div>
  )
}
