'use client';

import { useLanguage } from '@/context/LanguageContext';
import { ChatIcon, HandshakeIcon, PhoneIcon, RupeeIcon, WheatIcon } from './icons';

const icons = [HandshakeIcon, PhoneIcon, WheatIcon, ChatIcon, RupeeIcon];

export function HowItWorks() {
  const { t } = useLanguage();

  return (
    <section id="how-it-works" className="py-16 sm:py-24">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="max-w-2xl">
          <p className="inline-flex items-center gap-2 rounded-pill bg-white px-4 py-1.5 text-sm font-bold text-canal shadow-sm">
            {t.howItWorks.eyebrow}
          </p>
          <h2 className="font-display mt-4 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">{t.howItWorks.title}</h2>
          <p className="mt-3 text-base leading-relaxed text-ink-soft">{t.howItWorks.subtitle}</p>
        </div>

        {/*
          IMAGE: how-it-works-field-visit.png — see IMAGE_PROMPTS.md, section "How It Works"
          Drop generated file at: public/images/how-it-works/how-it-works-field-visit.png
        */}
        <div className="blob-2 mt-10 aspect-[21/9] w-full overflow-hidden bg-white/60">
          <img
            src="/images/how-it-works/how-it-works-field-visit.png"
            alt="A Khetora field partner sitting with a farming family in Haryana, explaining the platform in person"
            className="h-full w-full object-cover"
            onError={(e) => {
              (e.target as HTMLImageElement).style.display = 'none';
            }}
          />
        </div>

        <ol className="mt-12 space-y-8">
          {t.howItWorks.steps.map((step, i) => {
            const Icon = icons[i % icons.length];
            return (
              <li key={i} className="flex flex-col gap-4 sm:flex-row sm:items-start sm:gap-6">
                <div className="flex items-center gap-4 sm:flex-col sm:items-center">
                  <span className="text-sm font-extrabold text-gold-dark sm:text-xs">STEP {i + 1}</span>
                  <div className="blob-icon flex h-14 w-14 shrink-0 items-center justify-center bg-paddy text-white">
                    <Icon className="h-7 w-7" />
                  </div>
                </div>
                <div className="flex-1 pb-2">
                  <h3 className="font-display text-xl font-bold text-ink">{step.title}</h3>
                  <p className="mt-2 max-w-2xl text-base leading-relaxed text-ink-soft">{step.description}</p>
                </div>
              </li>
            );
          })}
        </ol>
      </div>
    </section>
  );
}