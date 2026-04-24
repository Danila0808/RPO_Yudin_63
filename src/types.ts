export type Role = "admin" | "user" | "terminal";

export type NavSection =
  | "overview"
  | "profile"
  | "users"
  | "terminals"
  | "cards"
  | "keys"
  | "transactions"
  | "terminal-tools"
  | "terminal-overview"
  | "terminal-keys"
  | "terminal-authorize";

export interface Session {
  token: string;
  role: Role;
  entity_type: string;
  entity_id: number;
  subject: string;
}

export interface LoginResponse {
  access_token: string;
  role: Role;
  entity_type: string;
  entity_id: number;
}

export interface UserRecord {
  id: number;
  login: string;
  name: string;
  is_admin: boolean;
  created_at?: string;
}

export interface KeyRecord {
  id: number;
  name: string;
  key_value: string;
  version: string;
  description?: string | null;
}

export interface AuthorizationResult {
  approved?: boolean;
  status: string;
  reason_code: string;
  balance_after?: number | null;
}

export interface AuthorizationHistoryItem extends AuthorizationResult {
  submitted_at: string;
}

export type PrimitiveFormValue = string | number | boolean | null;

export type ResourceFormState = Record<string, PrimitiveFormValue>;

export type ResourceRecord = Record<string, unknown> & { id?: number };

export type ResourceFieldType =
  | "text"
  | "password"
  | "textarea"
  | "checkbox"
  | "number"
  | "select"
  | "datetime-local";

export interface ResourceField {
  name: string;
  label: string;
  type: ResourceFieldType;
  placeholder?: string;
  options?: string[];
  requiredOnCreate?: boolean;
  requiredOnUpdate?: boolean;
}

export interface ResourceConfig {
  key: string;
  title: string;
  path: string;
  filters: ResourceField[];
  fields: ResourceField[];
  columns: string[];
}

export type ResourceConfigMap = Record<string, ResourceConfig>;
