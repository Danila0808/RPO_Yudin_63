import type {
  PrimitiveFormValue,
  ResourceConfig,
  ResourceConfigMap,
  ResourceFormState,
  ResourceRecord
} from "./types";

export const resourceConfigs: ResourceConfigMap = {
  users: {
    key: "users",
    title: "Пользователи",
    path: "/users",
    filters: [{ name: "login", label: "Логин", type: "text" }],
    fields: [
      { name: "login", label: "Логин", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "name", label: "Имя", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "password", label: "Пароль", type: "password", requiredOnCreate: true },
      { name: "is_admin", label: "Администратор", type: "checkbox" }
    ],
    columns: ["id", "login", "name", "is_admin", "created_at"]
  },
  terminals: {
    key: "terminals",
    title: "Терминалы",
    path: "/terminals",
    filters: [
      { name: "serial_number", label: "Серийный номер", type: "text" },
      { name: "name", label: "Название", type: "text" }
    ],
    fields: [
      { name: "serial_number", label: "Серийный номер", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "name", label: "Название", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "location", label: "Адрес / локация", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "description", label: "Описание", type: "textarea" },
      { name: "login", label: "Логин терминала", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "password", label: "Пароль терминала", type: "password", requiredOnCreate: true },
      { name: "is_active", label: "Активен", type: "checkbox" }
    ],
    columns: ["id", "serial_number", "name", "location", "login", "is_active"]
  },
  keys: {
    key: "keys",
    title: "Ключи",
    path: "/keys",
    filters: [
      { name: "name", label: "Название", type: "text" },
      { name: "version", label: "Версия", type: "text" }
    ],
    fields: [
      { name: "name", label: "Название", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "key_value", label: "Значение ключа", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "version", label: "Версия", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "description", label: "Описание", type: "textarea" }
    ],
    columns: ["id", "name", "version", "key_value", "created_at"]
  },
  cards: {
    key: "cards",
    title: "Карты",
    path: "/cards",
    filters: [
      { name: "card_number", label: "Номер карты", type: "text" },
      { name: "owner_name", label: "Владелец", type: "text" },
      { name: "is_blocked", label: "Блокировка", type: "select", options: ["", "true", "false"] }
    ],
    fields: [
      { name: "card_number", label: "Номер карты", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "balance", label: "Баланс", type: "number" },
      { name: "is_blocked", label: "Заблокирована", type: "checkbox" },
      { name: "owner_name", label: "Владелец", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "key_id", label: "ID ключа", type: "number", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "expires_at", label: "Срок действия", type: "datetime-local" }
    ],
    columns: ["id", "card_number", "owner_name", "balance", "is_blocked", "key_id", "expires_at"]
  },
  transactions: {
    key: "transactions",
    title: "Транзакции",
    path: "/transactions",
    filters: [
      { name: "status", label: "Статус", type: "text" },
      { name: "card_id", label: "ID карты", type: "number" },
      { name: "terminal_id", label: "ID терминала", type: "number" }
    ],
    fields: [
      { name: "card_id", label: "ID карты", type: "number" },
      { name: "terminal_id", label: "ID терминала", type: "number" },
      { name: "amount", label: "Сумма", type: "number", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "status", label: "Статус", type: "text", requiredOnCreate: true, requiredOnUpdate: true },
      { name: "reason_code", label: "Код причины", type: "text" },
      { name: "authorized_at", label: "Время авторизации", type: "datetime-local" }
    ],
    columns: ["id", "card_id", "terminal_id", "amount", "status", "reason_code", "authorized_at", "created_at"]
  }
};

export function createEmptyForm(config: ResourceConfig): ResourceFormState {
  return config.fields.reduce<ResourceFormState>((accumulator, field) => {
    accumulator[field.name] = field.type === "checkbox" ? false : "";
    return accumulator;
  }, {});
}

export function normalizeRecordForForm(config: ResourceConfig, record: ResourceRecord): ResourceFormState {
  const base = createEmptyForm(config);

  for (const field of config.fields) {
    const value = record[field.name];

    if (field.type === "checkbox") {
      base[field.name] = Boolean(value);
      continue;
    }

    if (field.type === "datetime-local") {
      base[field.name] = typeof value === "string" && value ? toDatetimeLocal(value) : "";
      continue;
    }

    base[field.name] = (value as PrimitiveFormValue | undefined) ?? "";
  }

  return base;
}

export function serializeForm(
  config: ResourceConfig,
  form: ResourceFormState,
  { isCreate = false }: { isCreate?: boolean } = {}
): Record<string, unknown> {
  const body: Record<string, unknown> = {};

  for (const field of config.fields) {
    const value = form[field.name];

    if (field.type === "checkbox") {
      body[field.name] = Boolean(value);
      continue;
    }

    if (field.type === "number") {
      body[field.name] = value === "" ? null : Number(value);
      continue;
    }

    if (field.type === "datetime-local") {
      body[field.name] = value ? new Date(String(value)).toISOString() : null;
      continue;
    }

    if (field.type === "password") {
      if (isCreate || value !== "") {
        body[field.name] = value;
      }
      continue;
    }

    body[field.name] = value;
  }

  return body;
}

function toDatetimeLocal(value: string): string {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    return "";
  }

  const offset = date.getTimezoneOffset();
  const localDate = new Date(date.getTime() - offset * 60_000);
  return localDate.toISOString().slice(0, 16);
}
