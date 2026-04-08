# capacitor-email-link

Open the mail app of the user's choice

## Install

To use npm

```bash
npm install capacitor-email-link
````

To use yarn

```bash
yarn add capacitor-email-link
```

Sync native files

```bash
npx cap sync
```

## API

<docgen-index>

* [`openInbox(...)`](#openinbox)
* [`openComposer(...)`](#opencomposer)
* [Interfaces](#interfaces)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

### openInbox(...)

```typescript
openInbox(options?: InboxOptions | undefined) => Promise<EmailApp | null>
```

| Param         | Type                                                  |
| ------------- | ----------------------------------------------------- |
| **`options`** | <code><a href="#inboxoptions">InboxOptions</a></code> |

**Returns:** <code>Promise&lt;<a href="#emailapp">EmailApp</a> | null&gt;</code>

--------------------


### openComposer(...)

```typescript
openComposer(options?: ComposeOptions | undefined) => Promise<EmailApp | null>
```

| Param         | Type                                                      |
| ------------- | --------------------------------------------------------- |
| **`options`** | <code><a href="#composeoptions">ComposeOptions</a></code> |

**Returns:** <code>Promise&lt;<a href="#emailapp">EmailApp</a> | null&gt;</code>

--------------------


### Interfaces


#### EmailApp

| Prop        | Type                |
| ----------- | ------------------- |
| **`app`**   | <code>string</code> |
| **`title`** | <code>string</code> |


#### InboxOptions

| Prop                    | Type                        |
| ----------------------- | --------------------------- |
| **`app`**               | <code>string \| null</code> |
| **`title`**             | <code>string</code>         |
| **`message`**           | <code>string</code>         |
| **`cancelLabel`**       | <code>string</code>         |
| **`removeText`**        | <code>boolean</code>        |
| **`defaultEmailLabel`** | <code>string</code>         |
| **`newTask`**           | <code>boolean</code>        |


#### ComposeOptions

| Prop             | Type                 |
| ---------------- | -------------------- |
| **`to`**         | <code>string</code>  |
| **`cc`**         | <code>string</code>  |
| **`bcc`**        | <code>string</code>  |
| **`subject`**    | <code>string</code>  |
| **`body`**       | <code>string</code>  |
| **`encodeBody`** | <code>boolean</code> |

</docgen-api>
