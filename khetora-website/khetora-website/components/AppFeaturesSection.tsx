'use client';

import Image from 'next/image';
import { useLanguage } from '@/context/LanguageContext';
import {
  MapPinIcon,
  TractorIcon,
  CloudSunIcon,
  RupeeIcon,
  ChatIcon,
  SchemeIcon,
} from './icons';

// One icon per pillar, in the same order as appFeatures.items in the
// translation files: land, equipment, weather, mandi, Saathi, schemes.
const icons = [MapPinIcon, TractorIcon, CloudSunIcon, RupeeIcon, ChatIcon, SchemeIcon];

const blobClasses = ['blob-1', 'blob-2', 'blob-3', 'blob-4', 'blob-5', 'blob-6'];

export function AppFeaturesSection() {
  const { t } = useLanguage();

  return (
    <section id="features" className="py-16 sm:py-24">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="max-w-2xl">
          <p className="inline-flex items-center gap-2 rounded-pill bg-white px-4 py-1.5 text-sm font-bold text-paddy shadow-sm">
            {t.appFeatures.eyebrow}
          </p>
          <h2 className="font-display mt-4 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">
            {t.appFeatures.title}
          </h2>
          <p className="mt-3 text-base leading-relaxed text-ink-soft">{t.appFeatures.subtitle}</p>
        </div>

        <div className="mt-12 grid grid-cols-1 gap-14 lg:grid-cols-[0.85fr_1.15fr] lg:items-center">
          {/* Real screenshots from the Khetora app */}
          <div className="relative mx-auto w-full max-w-sm lg:max-w-none">
            <div className="blob-1 media-frame aspect-[2/3] overflow-hidden border-4 border-white shadow-xl">
              <Image
                src="/images/app-showcase/features-showcase.png"
                alt={t.appFeatures.showcaseAlt}
                width={1024}
                height={1536}
                className="h-full w-full object-contain"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 gap-5 sm:grid-cols-2">
            {t.appFeatures.items.map((item, i) => {
              const Icon = icons[i % icons.length];
              const blob = blobClasses[i % blobClasses.length];
              return (
                <div key={i} className="flex items-start gap-4">
                  <div
                    className={`flex h-14 w-14 shrink-0 items-center justify-center bg-paddy text-white ${blob}`}
                  >
                    <Icon className="h-6 w-6" />
                  </div>
                  <div>
                    <h3 className="font-display text-lg font-bold text-ink">{item.title}</h3>
                    <p className="mt-1 text-sm leading-relaxed text-ink-soft">{item.description}</p>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}