'use client';

import { useLanguage } from '@/context/LanguageContext';
import { CoinsStackIcon } from './icons';

export function AboutSection() {
  const { t } = useLanguage();

  return (
    <section id="about" className="py-16 sm:py-24">
      <div className="mx-auto grid max-w-6xl grid-cols-1 gap-12 px-4 sm:px-6 lg:grid-cols-[1fr_0.8fr] lg:gap-16">
        <div>
          <p className="text-sm font-bold uppercase tracking-wide text-gold-dark">{t.about.eyebrow}</p>
          <h2 className="font-display mt-3 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">
            {t.about.title}
          </h2>

          <div className="mt-6 space-y-4">
            {t.about.paragraphs.map((p, i) => (
              <p key={i} className="text-base leading-relaxed text-ink-soft">
                {p}
              </p>
            ))}
          </div>
        </div>

        <div className="flex flex-col gap-6">
          {/*
            IMAGE: about-village-elder-phone.png
            See IMAGE_PROMPTS.md, section "About". Drop generated file at:
            public/images/about/about-village-elder-phone.png
          */}
          <div className="blob-2 aspect-[4/3] w-full overflow-hidden bg-white/60">
            <img
              src="/images/about/about-village-elder-phone.png"
              alt="An elder farmer in Haryana looking at mandi prices with a Khetora field partner"
              className="h-full w-full object-cover"
              onError={(e) => {
                (e.target as HTMLImageElement).style.display = 'none';
              }}
            />
          </div>

          <div className="blob-4 bg-paddy p-8 text-white">
            <CoinsStackIcon className="h-9 w-9 text-gold-light" />
            <p className="font-display mt-3 text-3xl font-extrabold">{t.about.calloutStat}</p>
            <p className="mt-2 text-sm leading-relaxed text-white/85">{t.about.calloutLabel}</p>
          </div>
        </div>
      </div>
    </section>
  );
}