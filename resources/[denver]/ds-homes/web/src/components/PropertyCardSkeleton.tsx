export default function PropertyCardSkeleton() {
  return (
    <div className="animate-pulse">
      <div className="relative aspect-square rounded-xl overflow-hidden mb-3 bg-muted/30">
        <div className="absolute bottom-3 left-3 px-2.5 py-1 rounded-full bg-muted/50 w-20 h-6" />
      </div>

      <div className="space-y-1">
        <div className="h-4 bg-muted/30 rounded w-3/4" />
        <div className="h-3 bg-muted/30 rounded w-1/2" />
        <div className="h-4 bg-muted/30 rounded w-1/3 mt-2" />
      </div>
    </div>
  );
}
