# Gerenciador de Tarefas — Projeto de Estudo

Projeto fullstack desenvolvido para treinar as tecnologias utilizadas no dia a dia de estágio: **C# .NET** no backend e **Flutter** no frontend.

## Tecnologias

| Camada | Tecnologia |
|--------|-----------|
| Backend (API) | C# .NET 10, ASP.NET Core, Swagger |
| Frontend (App) | Flutter (Dart), Material 3 |
| Comunicação | HTTP REST + JSON |

## Estrutura do Projeto

```
Tarefas-estudos-estagio/
├── backend/       → API RESTful em C# .NET
└── frontend/      → Aplicativo Flutter
```

## Backend — `backend/`

API RESTful com os seguintes endpoints:

| Método | Rota | Descrição |
|--------|------|-----------|
| GET | `/api/tarefas` | Lista todas as tarefas |
| GET | `/api/tarefas/{id}` | Busca uma tarefa por ID |
| POST | `/api/tarefas` | Cria uma nova tarefa |
| PUT | `/api/tarefas/{id}` | Atualiza uma tarefa |
| DELETE | `/api/tarefas/{id}` | Deleta uma tarefa |

### Como rodar o backend

```bash
cd backend
dotnet run
```

A API ficará disponível em `http://localhost:5108`.
Documentação Swagger: `http://localhost:5108/swagger`

## Frontend — `frontend/`

Aplicativo Flutter com as funcionalidades:

- Listar tarefas
- Criar tarefa
- Editar tarefa
- Marcar como concluída
- Deletar tarefa (com confirmação)
- Filtrar por: Todas / Pendentes / Concluídas

### Como rodar o frontend

```bash
cd frontend
flutter run -d chrome
```

> O backend precisa estar rodando antes de iniciar o frontend.

## Conceitos praticados

- Criação de API RESTful com ASP.NET Core
- Consumo de API HTTP no Flutter com o pacote `http`
- Serialização/deserialização de JSON
- Gerenciamento de estado com `setState`
- Separação de responsabilidades (models, services, widgets, pages)
- CORS para comunicação entre frontend e backend
- Boas práticas de C# e Flutter
