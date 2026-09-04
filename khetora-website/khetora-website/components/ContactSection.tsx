'use client';

import { useLanguage } from '@/context/LanguageContext';
import { MailIcon, PhoneIcon, WhatsAppIcon } from './icons';

// TODO: replace WhatsApp/phone with Khetora's real contact details before launch.
const WHATSAPP_NUMBER = '917307185487';
const PHONE_NUMBER = '+91 7307185487';
const EMAIL = 'Admin@khetora.com';

export function ContactSection() {
  const { t } = useLanguage();

  return (
    <section id="contact" className="py-16 sm:py-24">
      <div className="mx-auto max-w-4xl px-4 text-center sm:px-6">
        <p className="text-sm font-bold uppercase tracking-wide text-gold-dark">{t.contact.eyebrow}</p>
        <h2 className="font-display mt-3 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">{t.contact.title}</h2>
        <p className="mt-4 text-base leading-relaxed text-ink-soft">{t.contact.subtitle}</p>

        <div className="mt-8 grid grid-cols-1 gap-5 sm:grid-cols-3">
          <a
            href={`https://wa.me/${WHATSAPP_NUMBER}`}
            target="_blank"
            rel="noopener noreferrer"
            className="blob-2 flex flex-col items-center gap-3 bg-sprout-light p-7 transition hover:bg-sprout hover:text-white"
          >
            <WhatsAppIcon className="h-8 w-8" />
            <span className="font-display font-bold">{t.contact.whatsappLabel}</span>
          </a>
          <a
            href={`tel:${PHONE_NUMBER.replace(/\s/g, '')}`}
            className="blob-4 flex flex-col items-center gap-3 bg-white p-7 transition hover:bg-paddy hover:text-white"
          >
            <PhoneIcon className="h-8 w-8" />
            <span className="font-display font-bold">{t.contact.phoneLabel}</span>
            <span className="text-sm opacity-80">{PHONE_NUMBER}</span>
          </a>
          <a
            href={`mailto:${EMAIL}`}
            className="blob-6 flex flex-col items-center gap-3 bg-white p-7 transition hover:bg-paddy hover:text-white"
          >
            <MailIcon className="h-8 w-8" />
            <span className="font-display font-bold">{t.contact.emailLabel}</span>
            <span className="text-sm opacity-80">{EMAIL}</span>
          </a>
        </div>

        <p className="mt-6 text-sm text-ink-soft">{t.contact.formNote}</p>
      </div>
    </section>
  );
}
