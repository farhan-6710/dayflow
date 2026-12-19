import Phantom from "@/components/shared/Phantom";
import StatCard from "@/components/shared/StatCard";

// The row of number cards on dashboards and analytics
export default function StatsCards({ cards, isLoading = false }) {
  return (
    <Phantom loading={isLoading}>
      <div className="grid min-w-0 grid-cols-1 gap-3 min-[641px]:grid-cols-2 sm:gap-4 xl:grid-cols-4">
        {cards.map((card) => (
          <StatCard key={card.id} card={card} />
        ))}
      </div>
    </Phantom>
  );
}
