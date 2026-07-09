'use client';

import { useEffect, useState } from 'react';
import Image from 'next/image';

const VISIBLE_MS = 1400;
const FADE_MS = 500;

/**
 * A brief branded splash shown once per page load, using the real Khetora
 * logo mark. Purely decorative and layered on top of already-rendered
 * content underneath (see page.tsx) - so it never blocks real content from
 * showing up for someone on a slow connection or for search engines.
 */
export function LoadingSplash() {
  const [phase, setPhase] = useState<'in' | 'out' | 'gone'>('in');

  useEffect(() => {
    const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    const visibleDuration = prefersReducedMotion ? 400 : VISIBLE_MS;

    const outTimer = setTimeout(() => setPhase('out'), visibleDuration);
    const goneTimer = setTimeout(() => setPhase('gone'), visibleDuration + FADE_MS);

    return () => {
      clearTimeout(outTimer);
      clearTimeout(goneTimer);
    };
  }, []);

  if (phase === 'gone') return null;

  return (
    <div
      aria-hidden="true"
      className={`fixed inset-0 z-[60] flex items-center justify-center bg-bg transition-opacity duration-500 ${
        phase === 'out' ? 'pointer-events-none opacity-0' : 'opacity-100'
      }`}
    >
      <div className="w-40 animate-[splash-pop_0.7s_ease-out] sm:w-52">
        <Image
          src="/images/splash/khetora-splash.png"
          alt=""
          width={1254}
          height={1254}
          priority
          className="h-auto w-full"
        />
      </div>
    </div>
  );
}