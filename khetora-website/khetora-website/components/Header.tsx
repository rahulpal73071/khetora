'use client';

import { useState } from 'react';
import { useLanguage } from '@/context/LanguageContext';
import { LANGUAGE_LABELS, LanguageCode } from '@/lib/translations';
import { SproutIcon } from './icons';

const LANGUAGE_ORDER: LanguageCode[] = ['en', 'hi', 'pa', 'hry'];

export function Header() {
  const { t, language, setLanguage } = useLanguage();
  const [menuOpen, setMenuOpen] = useState(false);
  const [langMenuOpen, setLangMenuOpen] = useState(false);
  const [logoError, setLogoError] = useState(false);

  const navItems = [
    { href: '#app-demo', label: t.nav.appDemo },
    { href: '#features', label: t.nav.features },
    { href: '#about', label: t.nav.about },
    { href: '#roadmap', label: t.nav.phases },
    { href: '#how-it-works', label: t.nav.howItWorks },
    { href: '#villages', label: t.nav.villages },
    { href: '#contact', label: t.nav.contact },
  ];

  return (
    <header className="sticky top-0 z-40 bg-bg/90 backdrop-blur">
      <div className="mx-auto flex max-w-6xl items-center justify-between px-4 py-3 sm:px-6">
        {/* Logo */}
        {/* Logo */}
<a href="#top" className="flex items-center gap-3">
  {logoError ? (
    <>
      <SproutIcon className="h-14 w-14 text-paddy" />
      <span className="font-display text-3xl font-extrabold text-paddy">
        Khetora
      </span>
    </>
  ) : (
    <>
      <img
        src="/images/logo/khetora_logo.png"
        alt="Khetora"
        className="h-12 w-auto sm:h-16 lg:h-20"
        onError={() => setLogoError(true)}
      />
      <span className="font-display text-3xl font-extrabold text-paddy sm:text-4xl">
        Khetora
      </span>
    </>
  )}
</a>

        {/* Desktop Navigation */}
        <nav className="hidden items-center gap-4 xl:flex">
          {navItems.map((item) => (
            <a
              key={item.href}
              href={item.href}
              className="whitespace-nowrap text-sm font-semibold text-ink-soft transition hover:text-paddy"
            >
              {item.label}
            </a>
          ))}
        </nav>

        {/* Right Controls */}
        <div className="flex items-center gap-2">
          {/* Language Selector */}
          <div className="relative">
            <button
              onClick={() => setLangMenuOpen((v) => !v)}
              className="rounded-pill bg-white px-3 py-2 text-sm font-bold text-ink shadow-sm"
              aria-haspopup="listbox"
              aria-expanded={langMenuOpen}
            >
              {LANGUAGE_LABELS[language]}
            </button>

            {langMenuOpen && (
              <div className="absolute right-0 mt-2 w-40 overflow-hidden rounded-2xl bg-white shadow-xl">
                {LANGUAGE_ORDER.map((code) => (
                  <button
                    key={code}
                    onClick={() => {
                      setLanguage(code);
                      setLangMenuOpen(false);
                    }}
                    className={`block w-full px-4 py-3 text-left text-sm font-semibold hover:bg-bg ${
                      code === language ? 'text-paddy' : 'text-ink'
                    }`}
                  >
                    {LANGUAGE_LABELS[code]}
                  </button>
                ))}
              </div>
            )}
          </div>

          {/* Desktop CTA */}
          <a
            href="#contact"
            className="hidden rounded-pill bg-paddy px-4 py-2 text-sm font-bold text-white transition hover:bg-paddy-dark sm:inline-block"
          >
            {t.header.cta}
          </a>

          {/* Mobile Menu Button */}
          <button
            className="rounded-lg bg-white p-2 shadow-sm xl:hidden"
            onClick={() => setMenuOpen((v) => !v)}
            aria-label="Menu"
            aria-expanded={menuOpen}
          >
            <svg
              width="22"
              height="22"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
            >
              <path d="M4 6h16M4 12h16M4 18h16" />
            </svg>
          </button>
        </div>
      </div>

      {/* Mobile Navigation */}
      {menuOpen && (
        <nav className="bg-bg px-4 py-3 xl:hidden">
          <div className="flex flex-col gap-1">
            {navItems.map((item) => (
              <a
                key={item.href}
                href={item.href}
                onClick={() => setMenuOpen(false)}
                className="rounded-lg px-3 py-3 text-base font-semibold text-ink-soft hover:bg-white"
              >
                {item.label}
              </a>
            ))}

            <a
              href="#contact"
              onClick={() => setMenuOpen(false)}
              className="mt-2 rounded-pill bg-paddy px-4 py-3 text-center text-base font-bold text-white"
            >
              {t.header.cta}
            </a>
          </div>
        </nav>
      )}
    </header>
  );
}