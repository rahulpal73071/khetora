'use client';

type TrailMapProps = {
  villageNames: string[];
  variant?: 'compact' | 'full';
  className?: string;
};

/**
 * The site's signature visual element: a hand-drawn dashed trail connecting
 * pins for the six real Phase 1 villages, in roughly the order a field
 * partner would actually travel them (Karnal anchor, then the surrounding
 * villages, ending at Panipat). Encodes real geography rather than decorating
 * with an abstract pattern - reused small in the Hero and full-size in the
 * Villages section.
 */
export function TrailMap({ villageNames, variant = 'full', className = '' }: TrailMapProps) {
  // Hand-placed coordinates on a 0-100 grid, arranged like a walking route
  // rather than a literal map projection - order matches villageNames.
  const points = [
    { x: 14, y: 62 },
    { x: 28, y: 30 },
    { x: 46, y: 55 },
    { x: 62, y: 22 },
    { x: 78, y: 48 },
    { x: 90, y: 20 },
  ];

  const pathD = points
    .map((p, i) => `${i === 0 ? 'M' : 'L'} ${p.x} ${p.y}`)
    .join(' ');

  const isCompact = variant === 'compact';

  return (
    <svg
      viewBox="0 0 100 80"
      className={className}
      role="img"
      aria-label={`Trail connecting the villages: ${villageNames.join(', ')}`}
    >
      <path
        d={pathD}
        fill="none"
        stroke="var(--color-gold)"
        strokeWidth={isCompact ? 0.8 : 1}
        className="trail-dash"
        strokeLinecap="round"
      />
      {points.map((p, i) => (
        <g key={i}>
          <circle cx={p.x} cy={p.y} r={isCompact ? 1.6 : 2.2} fill="var(--color-paddy)" />
          <circle cx={p.x} cy={p.y} r={isCompact ? 3 : 4} fill="none" stroke="var(--color-paddy)" strokeWidth={0.5} opacity={0.35} />
          {!isCompact && villageNames[i] && (
            <text
              x={p.x}
              y={p.y - 5}
              textAnchor="middle"
              fontSize={4.2}
              fill="var(--color-ink)"
              fontWeight={600}
            >
              {villageNames[i]}
            </text>
          )}
        </g>
      ))}
    </svg>
  );
}