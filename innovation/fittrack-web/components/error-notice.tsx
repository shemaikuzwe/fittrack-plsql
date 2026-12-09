import { Button } from "@/components/ui/button"

export function ErrorNotice({ message, onRetry }: { message: string; onRetry?: () => void }) {
  return (
    <div
      role="alert"
      className="border-destructive/30 bg-destructive/10 flex flex-wrap items-center justify-between gap-3 rounded-md border p-4 text-sm"
    >
      <div>
        <p className="font-medium">Could not load this data</p>
        <p className="text-muted-foreground mt-1 font-mono text-xs break-words">{message}</p>
      </div>
      {onRetry && (
        <Button type="button" variant="outline" size="sm" onClick={onRetry}>
          Try again
        </Button>
      )}
    </div>
  )
}
