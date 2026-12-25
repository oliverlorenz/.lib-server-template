import { z } from 'zod';
import type { CredentialField } from '../server/definition.js';

// `target` marks fields that decide where requests go, see FIXED_CREDENTIALS.
// Values arrive as strings from headers and the consent form: use z.coerce for numbers.
export const credentialsSchema = z.strictObject({
  baseUrl: z.url(),
  token: z.string().min(1),
});

export type Credentials = z.infer<typeof credentialsSchema>;

export const credentialFields: Record<keyof Credentials, CredentialField> = {
  baseUrl: { label: 'Base URL', secret: false, target: true },
  token: { label: 'API token', secret: true, target: false },
};
