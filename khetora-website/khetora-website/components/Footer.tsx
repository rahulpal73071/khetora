'use client';

import { useLanguage } from '@/context/LanguageContext';
import { LANGUAGE_LABELS, LanguageCode } from '@/lib/translations';
import { SproutIcon } from './icons';

const LANGUAGE_ORDER: LanguageCode[] = ['en', 'hi', 'pa', 'hry'];

export function Footer() {
  const { t, language, setLanguage } = useLanguage();

  const links = [
    { href: '#about', label: t.nav.about },
    { href: '#villages', label: t.nav.villages },
    { href: '#roadmap', label: t.nav.phases },
    { href: '#how-it-works', label: t.nav.howItWorks },
  ];

  return (
    <footer className="bg-ink py-12 text-white/80">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="grid grid-cols-1 gap-10 sm:grid-cols-3">
          <div>
            <div className="font-display flex items-center gap-2 text-lg font-extrabold text-white">
              <SproutIcon className="h-6 w-6 text-gold-light" />
              Khetora
            </div>
            <p className="mt-3 max-w-xs text-sm leading-relaxed">{t.footer.tagline}</p>
          </div>

          <div>
            <h3 className="text-sm font-bold uppercase tracking-wide text-white/50">{t.footer.quickLinksTitle}</h3>
            <ul className="mt-3 space-y-2">
              {links.map((link) => (
                <li key={link.href}>
                  <a href={link.href} className="text-sm hover:text-gold-light">
                    {link.label}
                  </a>
                </li>
              ))}
            </ul>
          </div>

          <div>
            <h3 className="text-sm font-bold uppercase tracking-wide text-white/50">{t.footer.languagesTitle}</h3>
            <div className="mt-3 flex flex-wrap gap-2">
              {LANGUAGE_ORDER.map((code) => (
                <button
                  key={code}
                  onClick={() => setLanguage(code)}
                  className={`rounded-pill border px-3 py-1.5 text-sm font-semibold ${
                    code === language
                      ? 'border-gold-light bg-gold-light/10 text-gold-light'
                      : 'border-white/20 text-white/70 hover:border-white/40'
                  }`}
                >
                  {LANGUAGE_LABELS[code]}
                </button>
              ))}
            </div>
          </div>
        </div>

        <div className="mt-10 border-t border-white/10 pt-6 text-center text-xs text-white/40">
          © {new Date().getFullYear()} Khetora. {t.footer.rights}
        </div>
      </div>
    </footer>
  );
}