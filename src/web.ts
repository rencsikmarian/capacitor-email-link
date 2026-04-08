import { WebPlugin } from '@capacitor/core';

import type { EmailLinkPlugin, InboxOptions, ComposeOptions, EmailApp } from './definitions';

export class EmailLinkWeb extends WebPlugin implements EmailLinkPlugin {
  async openInbox(_options?: InboxOptions): Promise<EmailApp | null> {
    window.location.href = 'mailto:';
    return { app: 'mailto', title: 'Default Mail' };
  }

  async openComposer(options?: ComposeOptions): Promise<EmailApp | null> {
    const params = new URLSearchParams();
    if (options?.subject) params.set('subject', options.subject);
    if (options?.body) {
      params.set('body', options.encodeBody ? encodeURIComponent(options.body) : options.body);
    }
    if (options?.cc) params.set('cc', options.cc);
    if (options?.bcc) params.set('bcc', options.bcc);

    const query = params.toString();
    const mailto = `mailto:${options?.to ?? ''}${query ? '?' + query : ''}`;
    window.location.href = mailto;
    return { app: 'mailto', title: 'Default Mail' };
  }
}
