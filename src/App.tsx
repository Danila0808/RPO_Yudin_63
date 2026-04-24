import { useEffect, useState, type FormEvent, type ReactNode } from "react";
import { apiRequest, clearSession, loadSession, saveSession } from "./api";
import { createEmptyForm, normalizeRecordForForm, resourceConfigs, serializeForm } from "./resources";
import type {
  AuthorizationHistoryItem,
  AuthorizationResult,
  KeyRecord,
  LoginResponse,
  NavSection,
  ResourceConfig,
  ResourceField,
  ResourceFormState,
  ResourceRecord,
  Role,
  Session,
  UserRecord
} from "./types";

const navByRole: Record<Role, NavSection[]> = {
  admin: ["users", "terminals", "cards", "keys", "transactions"],
  user: ["profile", "terminals", "cards", "transactions"],
  terminal: ["terminal-keys", "terminal-authorize"]
};

const navMeta: Record<NavSection, { title: string; eyebrow: string }> = {
  overview: { title: "Обзор", eyebrow: "Control Room" },
  profile: { title: "Мой профиль", eyebrow: "Оператор" },
  users: { title: "Пользователи", eyebrow: "Администрирование" },
  terminals: { title: "Терминалы", eyebrow: "Инфраструктура" },
  cards: { title: "Карты", eyebrow: "MIFARE" },
  keys: { title: "Ключи", eyebrow: "Криптография" },
  transactions: { title: "Транзакции", eyebrow: "Операции" },
  "terminal-tools": { title: "Подсказки для терминала", eyebrow: "Shortcuts" },
  "terminal-overview": { title: "Терминал", eyebrow: "Workspace" },
  "terminal-keys": { title: "Ключи терминала", eyebrow: "Загрузка" },
  "terminal-authorize": { title: "Авторизация платежа", eyebrow: "Транзакция" }
};

const basePathByRole: Record<Role, string> = {
  admin: "/admin",
  user: "/operator",
  terminal: "/terminal"
};

interface LoginFormState {
  login: string;
  password: string;
}

interface ProfileFormState {
  login: string;
  name: string;
  password: string;
  is_admin: boolean;
}

interface AuthorizationFormState {
  card_number: string;
  amount: number | string;
}

export default function App() {
  const [session, setSession] = useState<Session | null>(() => loadSession());
  const [activeSection, setActiveSection] = useState<NavSection>(() => {
    const current = loadSession();
    return current
      ? getSectionFromPathname(window.location.pathname, current.role) ?? getDefaultSection(current.role)
      : "users";
  });

  useEffect(() => {
    const handlePopState = () => {
      if (!session) {
        return;
      }

      const nextSection = getSectionFromPathname(window.location.pathname, session.role);
      if (nextSection && navByRole[session.role].includes(nextSection)) {
        setActiveSection(nextSection);
      }
    };

    window.addEventListener("popstate", handlePopState);
    return () => window.removeEventListener("popstate", handlePopState);
  }, [session]);

  useEffect(() => {
    if (!session) {
      clearSession();
      if (window.location.pathname !== "/login") {
        window.history.replaceState({}, "", "/login");
      }
      return;
    }

    saveSession(session);

    const normalizedSection = navByRole[session.role].includes(activeSection)
      ? activeSection
      : getDefaultSection(session.role);

    if (normalizedSection !== activeSection) {
      setActiveSection(normalizedSection);
      return;
    }

    const nextPath = buildPath(session.role, normalizedSection);
    if (window.location.pathname !== nextPath) {
      window.history.replaceState({}, "", nextPath);
    }
  }, [activeSection, session]);

  if (!session) {
    return (
      <LoginScreen
        onLogin={(nextSession) => {
          setSession(nextSession);
          setActiveSection(getDefaultSection(nextSession.role));
        }}
      />
    );
  }

  const nav = navByRole[session.role];
  const meta = navMeta[activeSection];

  return (
    <div className="shell">
      <aside className="sidebar">
        <div className="identity-card">
          <span className={`role-pill role-${session.role}`}>{getRoleLabel(session.role)}</span>
          <strong>{session.subject}</strong>
          <span>ID сущности: {session.entity_id}</span>
        </div>

        <nav className="nav-stack">
          {nav.map((item) => (
            <button
              key={item}
              className={`nav-item ${activeSection === item ? "active" : ""}`}
              onClick={() => setActiveSection(item)}
              type="button"
            >
              <span>{navMeta[item].eyebrow}</span>
              <strong>{navMeta[item].title}</strong>
            </button>
          ))}
        </nav>

        <div className="sidebar-actions">
          <a className="ghost-link" href="/api/v1/swagger/index.html" target="_blank" rel="noreferrer">
            Swagger
          </a>
          <button
            className="logout-button"
            type="button"
            onClick={() => {
              setSession(null);
              setActiveSection("users");
            }}
          >
            Выйти
          </button>
        </div>
      </aside>

      <main className="content">
        <header className="content-header content-header--compact">
          <div>
            <span className="eyebrow">{meta.eyebrow}</span>
            <h2>{meta.title}</h2>
          </div>
        </header>

        {activeSection === "profile" && <ProfilePanel session={session} />}
        {activeSection === "users" && <ResourceManager session={session} config={resourceConfigs.users} />}
        {activeSection === "terminals" && <ResourceManager session={session} config={resourceConfigs.terminals} />}
        {activeSection === "cards" && <ResourceManager session={session} config={resourceConfigs.cards} />}
        {activeSection === "keys" && <ResourceManager session={session} config={resourceConfigs.keys} />}
        {activeSection === "transactions" && (
          <ResourceManager session={session} config={resourceConfigs.transactions} />
        )}
        {activeSection === "terminal-keys" && <TerminalKeysPanel session={session} />}
        {activeSection === "terminal-authorize" && <AuthorizePanel session={session} />}
      </main>
    </div>
  );
}

function LoginScreen({ onLogin }: { onLogin: (session: Session) => void }) {
  const [mode, setMode] = useState<"user" | "terminal">("user");
  const [form, setForm] = useState<LoginFormState>({ login: "", password: "" });
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSubmitting(true);
    setError("");

    try {
      const path = mode === "terminal" ? "/terminal/auth/login" : "/auth/login";
      const response = await apiRequest<LoginResponse>(path, {
        method: "POST",
        body: form
      });

      onLogin({
        token: response.access_token,
        role: response.role,
        entity_type: response.entity_type,
        entity_id: response.entity_id,
        subject: form.login
      });
    } catch (requestError) {
      setError(requestError instanceof Error ? requestError.message : "Не удалось выполнить вход");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="login-shell">
      <form className="login-card login-card--compact" onSubmit={handleSubmit}>
        <div className="mode-switch">
          <button className={mode === "user" ? "active" : ""} type="button" onClick={() => setMode("user")}>
            Пользователь
          </button>
          <button
            className={mode === "terminal" ? "active" : ""}
            type="button"
            onClick={() => setMode("terminal")}
          >
            Терминал
          </button>
        </div>

        <div className="login-fields">
          <input
            aria-label="Логин"
            type="text"
            value={form.login}
            onChange={(event) => setForm((current) => ({ ...current, login: event.target.value }))}
            placeholder="Логин"
            required
          />
          <input
            aria-label="Пароль"
            type="password"
            value={form.password}
            onChange={(event) => setForm((current) => ({ ...current, password: event.target.value }))}
            placeholder="Пароль"
            required
          />
        </div>

        {error ? <div className="error-banner">{error}</div> : null}

        <div className="login-actions">
          <button className="primary-button" disabled={submitting} type="submit">
            {submitting ? "Вход..." : "Войти"}
          </button>
        </div>
      </form>
    </div>
  );
}

function ProfilePanel({ session }: { session: Session }) {
  const [form, setForm] = useState<ProfileFormState>({ login: "", name: "", password: "", is_admin: false });
  const [status, setStatus] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let cancelled = false;

    async function loadProfile() {
      setLoading(true);
      try {
        const user = await apiRequest<UserRecord>(`/users/${session.entity_id}`, { token: session.token });
        if (!cancelled) {
          setForm({
            login: user.login ?? "",
            name: user.name ?? "",
            password: "",
            is_admin: Boolean(user.is_admin)
          });
          setStatus("");
        }
      } catch (error) {
        if (!cancelled) {
          setStatus(error instanceof Error ? error.message : "Не удалось загрузить профиль");
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    }

    void loadProfile();

    return () => {
      cancelled = true;
    };
  }, [session.entity_id, session.token]);

  async function handleSave(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setStatus("Сохраняем...");

    try {
      await apiRequest(`/users/${session.entity_id}`, {
        method: "PUT",
        token: session.token,
        body: form
      });
      setForm((current) => ({ ...current, password: "" }));
      setStatus("Профиль обновлен.");
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Не удалось сохранить профиль");
    }
  }

  if (loading) {
    return <PanelMessage text="Загружаем профиль..." />;
  }

  return (
    <section className="panel-stack">
      <form className="editor-card" onSubmit={handleSave}>
        <div className="card-header">
          <div>
            <span className="eyebrow">Self Service</span>
            <h3>Мой профиль</h3>
          </div>
          <span className="soft-badge">ID: {session.entity_id}</span>
        </div>

        <div className="form-grid">
          <FormField
            label="Логин"
            value={form.login}
            onChange={(value) => setForm((current) => ({ ...current, login: String(value) }))}
          />
          <FormField
            label="Имя"
            value={form.name}
            onChange={(value) => setForm((current) => ({ ...current, name: String(value) }))}
          />
          <FormField
            label="Новый пароль"
            value={form.password}
            type="password"
            placeholder="Оставьте пустым, чтобы не менять"
            onChange={(value) => setForm((current) => ({ ...current, password: String(value) }))}
          />
          {session.role === "admin" ? (
            <label className="checkbox-field">
              <input checked={form.is_admin} disabled type="checkbox" readOnly />
              <span>Флаг администратора (только для чтения)</span>
            </label>
          ) : null}
        </div>

        {status ? <div className="status-banner">{status}</div> : null}

        <div className="action-row">
          <button className="primary-button" type="submit">
            Сохранить профиль
          </button>
        </div>
      </form>
    </section>
  );
}

function ResourceManager({ session, config }: { session: Session; config: ResourceConfig }) {
  const [records, setRecords] = useState<ResourceRecord[]>([]);
  const [filters, setFilters] = useState<ResourceFormState>(() =>
    config.filters.reduce<ResourceFormState>((accumulator, field) => {
      accumulator[field.name] = "";
      return accumulator;
    }, {})
  );
  const [form, setForm] = useState<ResourceFormState>(() => createEmptyForm(config));
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [status, setStatus] = useState("");
  const [loading, setLoading] = useState(true);

  async function loadRecords(currentFilters: ResourceFormState = filters) {
    setLoading(true);

    try {
      const data = await apiRequest<ResourceRecord[]>(config.path, {
        token: session.token,
        query: currentFilters
      });
      setRecords(Array.isArray(data) ? data : []);
      setStatus("");
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Не удалось загрузить записи");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    void loadRecords();
  }, [config.path, session.token]);

  function selectRecord(record: ResourceRecord) {
    setSelectedId(typeof record.id === "number" ? record.id : null);
    setForm(normalizeRecordForForm(config, record));
    setStatus("");
  }

  function resetForm() {
    setSelectedId(null);
    setForm(createEmptyForm(config));
    setStatus("");
  }

  async function handleSave(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const isCreate = selectedId === null;
    setStatus(isCreate ? "Создаем запись..." : "Обновляем запись...");

    try {
      const body = serializeForm(config, form, { isCreate });
      const path = isCreate ? config.path : `${config.path}/${selectedId}`;

      await apiRequest(path, {
        method: isCreate ? "POST" : "PUT",
        token: session.token,
        body
      });

      await loadRecords();
      resetForm();
      setStatus(isCreate ? "Запись создана." : "Запись обновлена.");
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Не удалось сохранить запись");
    }
  }

  async function handleDelete() {
    if (selectedId === null) {
      return;
    }

    const confirmed = window.confirm("Удалить выбранную запись?");
    if (!confirmed) {
      return;
    }

    setStatus("Удаляем запись...");

    try {
      await apiRequest(`${config.path}/${selectedId}`, {
        method: "DELETE",
        token: session.token
      });
      await loadRecords();
      resetForm();
      setStatus("Запись удалена.");
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Не удалось удалить запись");
    }
  }

  function handleFilterSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    void loadRecords(filters);
  }

  return (
    <section className="workspace">
      <div className="workspace-main">
        <div className="editor-card">
          <div className="card-header">
            <div>
              <span className="eyebrow">List + Search</span>
              <h3>{config.title}</h3>
            </div>
            <button className="secondary-button" type="button" onClick={() => void loadRecords()}>
              Обновить
            </button>
          </div>

          <form className="filter-grid" onSubmit={handleFilterSubmit}>
            {config.filters.map((field) => (
              <DynamicInput
                key={field.name}
                field={field}
                value={filters[field.name]}
                onChange={(value) => setFilters((current) => ({ ...current, [field.name]: value }))}
              />
            ))}
            <div className="filter-actions filter-actions--centered">
              <button className="primary-button" type="submit">
                Применить фильтры
              </button>
            </div>
          </form>

          {loading ? (
            <PanelMessage text="Загружаем данные..." />
          ) : (
            <div className="table-shell">
              <table className="data-table">
                <thead>
                  <tr>
                    {config.columns.map((column) => (
                      <th key={column}>{column}</th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {records.map((record, index) => (
                    <tr
                      key={typeof record.id === "number" ? record.id : `${config.key}-${index}`}
                      className={record.id === selectedId ? "selected" : ""}
                      onClick={() => selectRecord(record)}
                    >
                      {config.columns.map((column) => (
                        <td key={`${record.id ?? index}-${column}`}>{formatCell(record[column])}</td>
                      ))}
                    </tr>
                  ))}
                  {!records.length ? (
                    <tr>
                      <td className="empty-cell" colSpan={config.columns.length}>
                        Записей пока нет или фильтр ничего не нашел.
                      </td>
                    </tr>
                  ) : null}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>

      <aside className="workspace-side">
        <form className="editor-card" onSubmit={handleSave}>
          <div className="card-header">
            <div>
              <span className="eyebrow">{selectedId === null ? "Create" : "Edit"}</span>
              <h3>{selectedId === null ? "Новая запись" : `Редактирование #${selectedId}`}</h3>
            </div>
            <button className="ghost-button" type="button" onClick={resetForm}>
              Очистить
            </button>
          </div>

          <div className="form-grid">
            {config.fields.map((field) => (
              <DynamicInput
                key={field.name}
                field={field}
                value={form[field.name]}
                required={selectedId === null ? field.requiredOnCreate : field.requiredOnUpdate}
                onChange={(value) => setForm((current) => ({ ...current, [field.name]: value }))}
              />
            ))}
          </div>

          {status ? <div className="status-banner">{status}</div> : null}

          <div className="action-row">
            <button className="primary-button" type="submit">
              {selectedId === null ? "Создать" : "Сохранить"}
            </button>
            <button className="danger-button" disabled={selectedId === null} onClick={handleDelete} type="button">
              Удалить
            </button>
          </div>
        </form>
      </aside>
    </section>
  );
}

function TerminalKeysPanel({ session }: { session: Session }) {
  const [keys, setKeys] = useState<KeyRecord[]>([]);
  const [status, setStatus] = useState("Нажмите кнопку, чтобы загрузить ключи.");

  async function handleLoad() {
    setStatus("Загружаем ключи...");

    try {
      const data = await apiRequest<KeyRecord[]>("/terminal/keys", { token: session.token });
      setKeys(data);
      setStatus(`Получено ключей: ${data.length}`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Не удалось загрузить ключи");
    }
  }

  return (
    <section className="panel-stack">
      <div className="editor-card">
        <div className="card-header">
          <div>
            <span className="eyebrow">Key Download</span>
            <h3>Ключи терминала</h3>
          </div>
          <button className="primary-button" type="button" onClick={() => void handleLoad()}>
            Загрузить ключи
          </button>
        </div>

        <div className="status-banner">{status}</div>

        <div className="key-grid">
          {keys.map((item) => (
            <div key={item.id} className="mini-card">
              <strong>{item.name}</strong>
              <span>Версия: {item.version}</span>
              <code>{item.key_value}</code>
              <p>{item.description || "Без описания"}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}

function AuthorizePanel({ session }: { session: Session }) {
  const [form, setForm] = useState<AuthorizationFormState>({
    card_number: "",
    amount: 200
  });
  const [status, setStatus] = useState("");
  const [history, setHistory] = useState<AuthorizationHistoryItem[]>([]);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    setStatus("Отправляем запрос авторизации...");

    try {
      const result = await apiRequest<AuthorizationResult>("/terminal/transactions/authorize", {
        method: "POST",
        token: session.token,
        body: {
          ...form,
          amount: Number(form.amount)
        }
      });

      setHistory((current) =>
        [{ ...result, submitted_at: new Date().toISOString() }, ...current].slice(0, 5)
      );
      setStatus(`Результат: ${result.status} / ${result.reason_code}`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Не удалось выполнить авторизацию");
    }
  }

  return (
    <section className="workspace">
      <div className="workspace-main">
        <form className="editor-card" onSubmit={handleSubmit}>
          <div className="card-header">
            <div>
              <span className="eyebrow">Payment Approval</span>
              <h3>Авторизация платежной транзакции</h3>
            </div>
          </div>

          <div className="form-grid">
            <FormField
              label="Номер карты"
              value={form.card_number}
              onChange={(value) => setForm((current) => ({ ...current, card_number: String(value) }))}
              placeholder="CARD-0001"
            />
            <FormField
              label="Сумма"
              type="number"
              value={form.amount}
              onChange={(value) => setForm((current) => ({ ...current, amount: String(value) }))}
            />
          </div>

          {status ? <div className="status-banner">{status}</div> : null}

          <div className="action-row">
            <button className="primary-button" type="submit">
              Проверить и авторизовать
            </button>
          </div>
        </form>
      </div>

      <aside className="workspace-side">
        <div className="editor-card">
          <div className="card-header">
            <div>
              <span className="eyebrow">Recent Results</span>
              <h3>Последние ответы</h3>
            </div>
          </div>

          <div className="history-list">
            {history.length ? (
              history.map((item, index) => (
                <div key={`${item.submitted_at}-${index}`} className="history-item">
                  <strong>{item.status}</strong>
                  <span>Причина: {item.reason_code}</span>
                  <span>Баланс после: {item.balance_after ?? "—"}</span>
                  <small>{new Date(item.submitted_at).toLocaleString()}</small>
                </div>
              ))
            ) : (
              <div className="empty-state">История пока пуста.</div>
            )}
          </div>
        </div>
      </aside>
    </section>
  );
}

function DynamicInput({
  field,
  value,
  onChange,
  required = false
}: {
  field: ResourceField;
  value: unknown;
  onChange: (value: string | boolean) => void;
  required?: boolean;
}) {
  if (field.type === "textarea") {
    return (
      <label>
        {field.label}
        <textarea value={String(value ?? "")} onChange={(event) => onChange(event.target.value)} />
      </label>
    );
  }

  if (field.type === "checkbox") {
    return (
      <label className="checkbox-field">
        <input checked={Boolean(value)} onChange={(event) => onChange(event.target.checked)} type="checkbox" />
        <span>{field.label}</span>
      </label>
    );
  }

  if (field.type === "select") {
    return (
      <label>
        {field.label}
        <select value={String(value ?? "")} onChange={(event) => onChange(event.target.value)}>
          {field.options?.map((option) => (
            <option key={option} value={option}>
              {option === "" ? "Все" : option}
            </option>
          ))}
        </select>
      </label>
    );
  }

  return (
    <label>
      {field.label}
      <input
        type={field.type || "text"}
        value={String(value ?? "")}
        required={required}
        placeholder={field.placeholder}
        onChange={(event) => onChange(event.target.value)}
      />
    </label>
  );
}

function FormField({
  label,
  value,
  onChange,
  type = "text",
  placeholder = ""
}: {
  label: string;
  value: string | number;
  onChange: (value: string) => void;
  type?: string;
  placeholder?: string;
}) {
  return (
    <label>
      {label}
      <input
        type={type}
        value={String(value)}
        placeholder={placeholder}
        onChange={(event) => onChange(event.target.value)}
      />
    </label>
  );
}

function PanelMessage({ text }: { text: string }) {
  return <div className="empty-state">{text}</div>;
}

function getDefaultSection(role: Role): NavSection {
  return navByRole[role][0];
}

function getRoleLabel(role: Role): string {
  if (role === "admin") {
    return "admin";
  }

  if (role === "user") {
    return "operator";
  }

  return "terminal";
}

function getSectionFromPathname(pathname: string, role: Role): NavSection | null {
  const base = basePathByRole[role];
  if (!pathname.startsWith(base)) {
    return null;
  }

  const slug = pathname.slice(base.length + 1);
  const match = navByRole[role].find((section) => section === slug);
  return match ?? null;
}

function buildPath(role: Role, section: NavSection): string {
  return `${basePathByRole[role]}/${section}`;
}

function formatCell(value: unknown): string {
  if (typeof value === "boolean") {
    return value ? "true" : "false";
  }

  if (value === null || value === undefined || value === "") {
    return "—";
  }

  return String(value);
}

function InfoCard({
  title,
  value,
  children
}: {
  title: string;
  value?: string;
  children: ReactNode;
}) {
  return (
    <div className="mini-card">
      <span className="eyebrow">{title}</span>
      {value ? <strong>{value}</strong> : null}
      <p>{children}</p>
    </div>
  );
}
