'use client';

import { useLanguage } from '@/context/LanguageContext';
import { CloudSunIcon, MapPinIcon, ShieldIcon, TruckIcon } from './icons';

const icons = [MapPinIcon, CloudSunIcon, ShieldIcon, TruckIcon];
const blobClasses = ['blob-5', 'blob-1', 'blob-3', 'blob-6'];

export function Phase3Section() {
  const { t } = useLanguage();

  return (
    <section className="py-16 sm:py-24">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="blob-3 bg-paddy px-6 py-10 sm:px-12 sm:py-14">
          <div className="max-w-2xl">
            <p className="inline-flex items-center gap-2 rounded-pill bg-white/10 px-4 py-1.5 text-sm font-bold text-gold-light">
              {t.phase3.eyebrow}
            </p>
            <h2 className="font-display mt-4 text-3xl font-extrabold leading-tight text-white sm:text-4xl">{t.phase3.title}</h2>
            <p className="mt-4 text-base leading-relaxed text-white/85">{t.phase3.description}</p>
          </div>

          <div className="mt-10 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
            {t.phase3.points.map((point, i) => {
              const Icon = icons[i % icons.length];
              return (
                <div key={i} className={`${blobClasses[i % blobClasses.length]} border border-white/15 bg-white/5 p-6`}>
                  <div className="blob-icon flex h-12 w-12 items-center justify-center bg-white/10 text-gold-light">
                    <Icon className="h-6 w-6" />
                  </div>
                  <h3 className="font-display mt-4 text-lg font-bold text-white">{point.title}</h3>
                  <p className="mt-2 text-sm leading-relaxed text-white/75">{point.description}</p>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}