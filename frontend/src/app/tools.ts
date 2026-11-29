const labelCollator = new Intl.Collator(undefined, { numeric: true });

export function compareLabels(a: string, b: string): number {
  return labelCollator.compare(a, b);
}

export function formatDuration(milliseconds: number | null): string {
  if (!milliseconds) return '';
  const minutes = Math.floor(milliseconds / 60000);
  const seconds = Math.floor((milliseconds % 60000) / 1000);
  return `${minutes}:${seconds.toString().padStart(2, '0')}`;
}
