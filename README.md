# SubTrack — Gestor de subscrições

Aplicação móvel em Flutter para registar subscrições (streaming, música, ginásio, software…), saber quanto se gasta por mês e por ano e acompanhar as próximas cobranças.

**UC:** Computação Móvel · ISPGAYA 2026/2027 · Docente: Sérgio Teixeira
**Entrega:** Milestone 1 / TP1
**Grupo:** _(preencher: nomes e números dos elementos)_

---

## Como executar

Requisitos: Flutter 3.22 ou superior (Dart 3.4+).

```bash
# 1. Gerar as pastas de plataforma (android/, ios/, web/…).
#    Não substitui os ficheiros já existentes em lib/ e test/.
flutter create . --project-name subtrack --org pt.ispgaya

# 2. Instalar as dependências (gera o pubspec.lock)
flutter pub get

# 3. Executar
flutter run

# Testes unitários
flutter test
```

### Conta de demonstração

No primeiro arranque é criada automaticamente uma conta com 8 subscrições de exemplo:

| Email | Palavra-passe |
|---|---|
| `demo@subtrack.pt` | `demo1234` |

No ecrã de login, o botão **Usar** preenche estas credenciais. Também é possível criar uma conta nova e, no **Perfil**, carregar os dados de exemplo.

---

## Funcionalidades (Milestone 1)

| Critério | Implementação |
|---|---|
| **Rotas e ecrãs** | Rotas nomeadas centralizadas em `lib/routes.dart` (login, registo, principal, formulário, detalhe). Menu lateral (Drawer) + barra de navegação inferior (telemóvel) ou lateral (tablet/web). 7 ecrãs funcionais. |
| **Login e autenticação** | Registo com validação, login com hash SHA-256 da palavra-passe, opção "Manter sessão iniciada" (a sessão é recuperada ao reabrir a app) e terminar sessão com confirmação. |
| **CRUD e modelos** | Modelos `Subscription`, `AppUser`, `BillingCycle` e `SubscriptionCategory`. Listagem dinâmica com pesquisa, filtro por categoria e ordenação; criar, consultar, editar, pausar e remover (com "Anular"). |
| **Persistência local** | Hive (`lib/services/storage_service.dart`): utilizadores, subscrições, sessão e tema persistem após reiniciar a app. |
| **Formulários e validação** | Validação em tempo real, nome duplicado, preço (vírgula ou ponto, > 0, máx. 2 casas), data obrigatória, confirmação da palavra-passe, mensagens de feedback (SnackBar) e diálogos de confirmação. |
| **Código** | Organização por responsabilidades (`models/`, `services/`, `screens/`, `widgets/`, `utils/`), comentários e widgets reutilizáveis (`AppTextField`, `PrimaryButton`, `SubscriptionCard`, `StatCard`, `EmptyState`…). |
| **Estética** | Material 3, tema claro/escuro/sistema, layout adaptável (1, 2 ou 3 colunas; barra lateral em ecrãs ≥ 720 px). |
| **Extras** | Custo mensal/anual equivalente de cada ciclo, cobranças dos próximos 30 dias, destaque de cobranças a ≤ 3 dias, gasto por categoria, cálculo automático da próxima cobrança quando a data já passou, conta demo. |

## Estrutura

```
lib/
├── main.dart                  # Arranque: Hive, sessão, providers
├── app.dart                   # MaterialApp: tema, idioma pt-PT
├── routes.dart                # Rotas nomeadas
├── theme.dart                 # Temas claro/escuro
├── models/                    # Modelos de dados
├── services/                  # Persistência, autenticação, CRUD, preferências
├── screens/                   # Ecrãs
├── widgets/                   # Widgets reutilizáveis
└── utils/                     # Validadores, formatação, feedback
test/
└── widget_test.dart           # Testes unitários (validadores e modelo)
```

## Limitações conhecidas

- Os dados ficam apenas no dispositivo; não há sincronização entre dispositivos (prevista para a Milestone 2 com Firebase).
- A autenticação é local: serve para separar os dados de cada utilizador no mesmo dispositivo, não para segurança real.
- Não há notificações push das cobranças; os alertas são visuais dentro da app.
- Os preços estão sempre em euros (sem conversão de moeda).

## Milestone 2 (planeado)

Firebase Authentication e Cloud Firestore em vez do Hive, e uma API externa de câmbios para subscrições noutras moedas.
