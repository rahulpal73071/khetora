'use client';

import { useEffect, useRef, useState } from 'react';
import { useLanguage } from '@/context/LanguageContext';

const DEMO_MESSAGE_TYPE = 'khetora-demo-height';
// Fallback used only until the demo iframe reports its real height (or if,
// for some reason, it never does) - matches the demo's own aspect ratio so
// there's no layout jump either way.
const FALLBACK_ASPECT = 460 / 940;

/**
 * Embeds the actual interactive Khetora app prototype (public/demo/khetora-app-demo.html)
 * as a same-origin iframe, so it renders and works exactly as built - phone-number/OTP
 * login, land and equipment browsing, weather, mandi prices, the Saathi AI chat, and the
 * government schemes hub - without depending on any third-party host.
 *
 * The iframe's height is driven by the demo's own reported content height
 * (postMessage from khetora-app-demo.html) rather than a fixed aspect
 * ratio, so the whole phone mockup - bezel, screen and caption - is always
 * fully visible in one piece on every screen size, never clipped at the
 * bottom on narrower viewports.
 */
export function AppDemoSection() {
  const { t } = useLanguage();
  const frameRef = useRef<HTMLIFrameElement>(null);
  const wrapRef = useRef<HTMLDivElement>(null);
  const [height, setHeight] = useState<number | null>(null);

  useEffect(() => {
    function onMessage(e: MessageEvent) {
      if (!e.data || e.data.type !== DEMO_MESSAGE_TYPE) return;
      if (frameRef.current && e.source !== frameRef.current.contentWindow) return;
      const h = Number(e.data.height);
      if (h && Number.isFinite(h)) setHeight(Math.ceil(h));
    }
    window.addEventListener('message', onMessage);
    return () => window.removeEventListener('message', onMessage);
  }, []);

  return (
    <section id="app-demo" className="py-14 sm:py-20">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="mx-auto max-w-2xl text-center">
          <p className="inline-flex items-center gap-2 rounded-pill bg-white px-4 py-1.5 text-sm font-bold text-paddy shadow-sm">
            {t.appDemo.eyebrow}
          </p>
          <h2 className="font-display mt-4 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">
            {t.appDemo.title}
          </h2>
          <p className="mt-3 text-base leading-relaxed text-ink-soft">{t.appDemo.subtitle}</p>
        </div>

        <div ref={wrapRef} className="mx-auto mt-10 w-full max-w-[460px]">
          <div className="blob-3 overflow-hidden border border-gray-200 bg-ink shadow-2xl">
            <iframe
              ref={frameRef}
              src="/demo/khetora-app-demo.html"
              title={t.appDemo.iframeTitle}
              className="block w-full"
              style={{
                border: 0,
                height: height ? `${height}px` : undefined,
                aspectRatio: height ? undefined : `${FALLBACK_ASPECT * 1000} / 1000`,
              }}
              loading="lazy"
            />
          </div>
          <p className="mt-4 text-center text-sm text-ink-soft">{t.appDemo.note}</p>
        </div>
      </div>
    </section>
  );
}