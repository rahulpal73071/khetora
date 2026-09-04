'use client';

import { useLanguage } from '@/context/LanguageContext';
import { CoinsStackIcon, MapPinIcon, UsersIcon } from './icons';

const icons = [CoinsStackIcon, UsersIcon, MapPinIcon];
const blobClasses = ['blob-2', 'blob-5', 'blob-1'];

export function TrustSection() {
  const { t } = useLanguage();

  return (
    <section className="py-16 sm:py-24">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="grid grid-cols-1 gap-12 lg:grid-cols-[0.9fr_1.1fr]">
          <div>
            <p className="text-sm font-bold uppercase tracking-wide text-gold-dark">{t.trust.eyebrow}</p>
            <h2 className="font-display mt-3 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">{t.trust.title}</h2>
            <div className="mt-5 space-y-4">
              {t.trust.paragraphs.map((p, i) => (
                <p key={i} className="text-base leading-relaxed text-ink-soft">
                  {p}
                </p>
              ))}
            </div>

            {/*
              IMAGE: trust-team-in-field.png — see IMAGE_PROMPTS.md, section "Trust"
              Drop generated file at: public/images/trust/trust-team-in-field.png
            */}
            <div className="blob-6 media-frame mt-6 aspect-[16/10] w-full overflow-hidden">
              <img
                src="/images/trust/trust-team-in-field.png"
                alt="The small Khetora field team walking through a wheat field in Haryana"
                onError={(e) => {
                  (e.target as HTMLImageElement).style.display = 'none';
                }}
              />
            </div>

            <div className="mt-8">
              <p className="text-sm font-bold uppercase tracking-wide text-gold-dark">{t.trust.foundersIntro}</p>
              <div className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-2">
                {t.trust.founders.map((founder, i) => (
                  <div key={i} className="blob-2 bg-white p-5">
                    <h4 className="font-display text-lg font-bold text-ink">{founder.name}</h4>
                    <p className="text-xs font-bold uppercase tracking-wide text-gold-dark">{founder.role}</p>
                    <p className="mt-2 text-sm leading-relaxed text-ink-soft">{founder.credential}</p>
                  </div>
                ))}
              </div>
            </div>
          </div>

          <div className="grid grid-cols-1 gap-5">
            {t.trust.points.map((point, i) => {
              const Icon = icons[i % icons.length];
              return (
                <div key={i} className={`${blobClasses[i % blobClasses.length]} flex gap-4 bg-white p-6`}>
                  <div className="blob-icon flex h-11 w-11 shrink-0 items-center justify-center bg-paddy text-white">
                    <Icon className="h-5 w-5" />
                  </div>
                  <div>
                    <h3 className="font-display font-bold text-ink">{point.title}</h3>
                    <p className="mt-1 text-sm leading-relaxed text-ink-soft">{point.description}</p>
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