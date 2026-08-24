import i18next from 'i18next';
import Backend from 'i18next-fs-backend';
import middleware from 'i18next-http-middleware';
import i18nextICU from 'i18next-icu';

export async function initI18n() {
  await i18next
    .use(Backend)
    .use(middleware.LanguageDetector)
    .use(i18nextICU)
    .init({
      fallbackLng: 'en',
      preload: ['en', 'ar'],
      supportedLngs: ['en', 'ar'],
      ns: ['common'], // add more later: ["common","client"]
      backend: { loadPath: 'src/locales/{{lng}}/{{ns}}.json' },
      detection: {
        order: [
          'querystring',
          'cookie',
          'header',
          'session',
          'path',
          'subdomain',
        ],
        lookupQuerystring: 'lang',
        caches: false,
      },
      interpolation: { escapeValue: false },
      returnNull: false,
    });
  return i18next;
}

export { i18next };
export const i18nnHttp = middleware;
