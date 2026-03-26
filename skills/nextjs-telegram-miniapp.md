---
name: nextjs-telegram-miniapp
description: Next.js Telegram Mini App patterns — WebApp SDK integration, theme sync, auth flow, MainButton/BackButton usage, and mobile-first UI patterns.
---

# Next.js Telegram Mini App

## SDK Setup
```tsx
// app/layout.tsx
import Script from 'next/script';
import { TelegramProvider } from '@/components/telegram/TelegramProvider';

export default function RootLayout({ children }) {
  return (
    <html>
      <head>
        <Script src="https://telegram.org/js/telegram-web-app.js" strategy="beforeInteractive" />
      </head>
      <body>
        <TelegramProvider>{children}</TelegramProvider>
      </body>
    </html>
  );
}
```

## useTelegram Hook
```tsx
'use client';
import { useContext } from 'react';
import { TelegramContext } from './TelegramProvider';

export function useTelegram() {
  const webApp = useContext(TelegramContext);
  return {
    webApp,
    user: webApp?.initDataUnsafe?.user,
    initData: webApp?.initData,
    colorScheme: webApp?.colorScheme,
    isReady: !!webApp,
    close: () => webApp?.close(),
    expand: () => webApp?.expand(),
    haptic: webApp?.HapticFeedback,
  };
}
```

## Auth Pattern
```tsx
// API calls always include initData
const api = {
  async get(path: string) {
    const { initData } = useTelegram();
    return fetch(`/api${path}`, {
      headers: { 'X-Telegram-Init-Data': initData || '' },
    }).then(r => r.json());
  },
};
```

## Theme CSS Variables
```css
/* Telegram auto-injects these CSS variables */
--tg-theme-bg-color
--tg-theme-text-color
--tg-theme-hint-color
--tg-theme-link-color
--tg-theme-button-color
--tg-theme-button-text-color
--tg-theme-secondary-bg-color
--tg-theme-header-bg-color
--tg-theme-accent-text-color
--tg-theme-section-bg-color
--tg-theme-section-header-text-color
--tg-theme-subtitle-text-color
--tg-theme-destructive-text-color
```

## Mobile-First Rules
- Min touch target: 44x44px
- Min font: 16px (prevents iOS zoom)
- Use `dvh` not `vh` for viewport height
- `overscroll-behavior: none` on body
- Avoid fixed positioning (Telegram handles viewport)
- Test on both iOS and Android Telegram clients
