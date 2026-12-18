import Phantom from "@/components/shared/Phantom";
import StatCard from "@/components/shared/StatCard";
import type { StatCardItem } from "@/types/shared/statCard";

type StatsCardsProps = {
  cards: StatCardItem[];
  isLoading?: boolean;
};

export default function StatsCards({ cards, isLoading = false }: StatsCardsProps) {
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
