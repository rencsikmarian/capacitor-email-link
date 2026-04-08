import { registerPlugin } from '@capacitor/core';

import type { EmailLinkPlugin } from './definitions';

const EmailLink = registerPlugin<EmailLinkPlugin>('EmailLink', {
  web: () => import('./web').then((m) => new m.EmailLinkWeb()),
});

export * from './definitions';
export { EmailLink };
