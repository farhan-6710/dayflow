import { Phantom } from "@/shared/components/Phantom";
import { StatCard } from "@/shared/components/StatCard";
import type { StatCardItem } from "@/shared/types/components";

type StatsCardsProps = {
  cards: StatCardItem[];
  isLoading?: boolean;
};

const gridClassName = "grid min-w-0 grid-cols-1 gap-3 min-[641px]:grid-cols-2 sm:gap-4 xl:grid-cols-4";

export function StatsCards({ cards, isLoading = false }: StatsCardsProps) {
  const grid = (
    <div className={gridClassName}>
      {cards.map((card) => (
        <StatCard key={card.id} card={card} />
      ))}
    </div>
  );

  return isLoading ? <Phantom>{grid}</Phantom> : grid;
}
