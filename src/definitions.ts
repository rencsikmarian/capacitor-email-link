export interface InboxOptions {
  app?: string | null;
  title?: string;
  message?: string;
  cancelLabel?: string;
  removeText?: boolean;
  defaultEmailLabel?: string;
  newTask?: boolean; // Android only
}

export interface ComposeOptions extends InboxOptions {
  to?: string;
  cc?: string;
  bcc?: string;
  subject?: string;
  body?: string;
  encodeBody?: boolean;
}

export interface EmailApp {
  app: string;
  title: string;
}

export interface EmailLinkPlugin {
  openInbox(options?: InboxOptions): Promise<EmailApp | null>;
  openComposer(options?: ComposeOptions): Promise<EmailApp | null>;
}
