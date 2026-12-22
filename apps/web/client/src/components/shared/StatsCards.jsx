import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import StatCard from "@/components/shared/StatCard";
import TabFadeIn from "@/components/shared/TabFadeIn";

// The row of number cards on dashboards and analytics
// tab: the chosen filter, if there is one. The cards come in again when it changes
export default function StatsCards({ cards, isLoading = false, tab }) {
  return (
    <LoadingSkeleton loading={isLoading}>
      <TabFadeIn tab={tab} className="grid min-w-0 grid-cols-1 gap-3 min-[641px]:grid-cols-2 sm:gap-4 xl:grid-cols-4">
        {cards.map((card) => (
          <StatCard key={card.id} card={card} />
        ))}
      </TabFadeIn>
    </LoadingSkeleton>
  );
}
