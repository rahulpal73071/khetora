'use client';

import { useLanguage } from '@/context/LanguageContext';
import { TrailMap } from './TrailMap';

const imageSlugs = [
  'hisar-survey-visit',
  'bhiwani-mixed-crops',
  'rohtak-wheat-fields',
  'charkhi-dadri-small-holdings',
];

const blobClasses = ['blob-1', 'blob-2', 'blob-3', 'blob-4'];

export function VillagesSection() {
  const { t } = useLanguage();
  const villageNames = t.villages.list.map((v) => v.name);

  return (
    <section id="villages" className="py-16 sm:py-24">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="max-w-2xl">
          <p className="inline-flex items-center gap-2 rounded-pill bg-white px-4 py-1.5 text-sm font-bold text-paddy shadow-sm">
            {t.villages.eyebrow}
          </p>
          <h2 className="font-display mt-4 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">{t.villages.title}</h2>
          <p className="mt-3 text-base leading-relaxed text-ink-soft">{t.villages.subtitle}</p>
        </div>

        <div className="blob-4 mt-10 bg-white/70 p-4 sm:p-10">
          <TrailMap villageNames={villageNames} variant="full" className="mx-auto h-auto w-full max-w-3xl" />
        </div>

        <div className="mt-10 grid grid-cols-1 gap-6 sm:grid-cols-2">
          {t.villages.list.map((village, i) => (
            <div key={i} className={`${blobClasses[i % blobClasses.length]} overflow-hidden bg-white`}>
              {/*
                IMAGE: villages/{slug}.png — one photo per survey district.
                Drop each generated file at: public/images/villages/{slug}.png
              */}
              <div className="media-frame aspect-[16/10] w-full">
                <img
                  src={`/images/villages/${imageSlugs[i]}.png`}
                  alt={`${village.name} village, Haryana`}
                  onError={(e) => {
                    (e.target as HTMLImageElement).style.display = 'none';
                  }}
                />
              </div>
              <div className="p-6">
                <h3 className="font-display text-xl font-extrabold text-ink">{village.name}</h3>
                <p className="mt-1 text-sm font-bold text-gold-dark">{village.tagline}</p>
                <p className="mt-3 text-sm leading-relaxed text-ink-soft">{village.description}</p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}