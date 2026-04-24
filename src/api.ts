import type { Session } from "./types";

const API_BASE = "/api/v1";
const SESSION_STORAGE_KEY = "transport-auth-session";

type RequestMethod = "GET" | "POST" | "PUT" | "DELETE";

interface ApiRequestOptions {
  method?: RequestMethod;
  token?: string;
  body?: unknown;
  query?: Record<string, unknown>;
}

interface ErrorPayload {
  error?: {
    message?: string;
  };
  message?: string;
}

export async function apiRequest<TResponse>(
  path: string,
  { method = "GET", token, body, query }: ApiRequestOptions = {}
): Promise<TResponse> {
  const url = new URL(`${window.location.origin}${API_BASE}${path}`);

  if (query) {
    for (const [key, value] of Object.entries(query)) {
      if (value !== "" && value !== null && value !== undefined) {
        url.searchParams.set(key, String(value));
      }
    }
  }

  const headers: Record<string, string> = {
    Accept: "application/json"
  };

  if (body !== undefined) {
    headers["Content-Type"] = "application/json";
  }

  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const response = await fetch(url, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined
  });

  if (response.status === 204) {
    return null as TResponse;
  }

  const text = await response.text();
  const data = text ? safeJsonParse(text) : null;

  if (!response.ok) {
    const payload = data as ErrorPayload | string | null;
    const message =
      typeof payload === "object" && payload !== null
        ? payload.error?.message || payload.message || `HTTP ${response.status}`
        : `HTTP ${response.status}`;
    throw new Error(message);
  }

  return data as TResponse;
}

function safeJsonParse(text: string): unknown {
  try {
    return JSON.parse(text);
  } catch {
    return text;
  }
}

function isRole(value: unknown): value is Session["role"] {
  return value === "admin" || value === "user" || value === "terminal";
}

function isSession(value: unknown): value is Session {
  if (typeof value !== "object" || value === null) {
    return false;
  }

  const candidate = value as Partial<Session>;
  return (
    typeof candidate.token === "string" &&
    typeof candidate.subject === "string" &&
    typeof candidate.entity_type === "string" &&
    typeof candidate.entity_id === "number" &&
    isRole(candidate.role)
  );
}

export function loadSession(): Session | null {
  const raw = localStorage.getItem(SESSION_STORAGE_KEY);
  if (!raw) {
    return null;
  }

  try {
    const parsed = JSON.parse(raw) as unknown;
    return isSession(parsed) ? parsed : null;
  } catch {
    return null;
  }
}

export function saveSession(session: Session): void {
  localStorage.setItem(SESSION_STORAGE_KEY, JSON.stringify(session));
}

export function clearSession(): void {
  localStorage.removeItem(SESSION_STORAGE_KEY);
}
