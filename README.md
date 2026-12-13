# MMCOE RAG Chatbot (n8n + Supabase + Google Gemini)

A Retrieval-Augmented Generation (RAG) chatbot that answers questions about
**MMCOE** (Marathwada Mitra Mandal's College of Engineering, Pune) — college info,
campus facilities, departments, admissions and more — using a PDF knowledge base.

Built entirely with **n8n** (no-code workflow automation), **Supabase pgvector**
as the vector database and **Google Gemini** for embeddings and chat.

## How it works

The project has two flows inside one n8n workflow.

**1. Ingestion (run once, or whenever the PDF changes)**

```
Manual Trigger → Google Drive (download PDF) → Supabase Vector Store (insert)
                                                  ├─ Default Data Loader (splits PDF into chunks)
                                                  └─ Gemini Embeddings (turns chunks into vectors)
```

**2. Chat (runs on every user message)**

```
Chat Trigger → AI Agent ── Gemini Chat Model (the "brain")
                       └── Supabase Vector Store tool (searches the knowledge base)
                               └─ Gemini Embeddings (embeds the question)
```

When a user asks a question, the agent calls the knowledge-base tool, Supabase
returns the most similar chunks via the `match_rag` function, and Gemini writes
an answer grounded in those chunks.

## Tech stack

| Component        | Tool                                   |
|------------------|----------------------------------------|
| Orchestration    | n8n                                    |
| Vector database  | Supabase (Postgres + pgvector)         |
| Embeddings       | Google Gemini (`text-embedding-004`)   |
| LLM              | Google Gemini chat model               |
| Document source  | Google Drive (PDF)                     |

## Repository structure

```
.
├── workflows/
│   └── mmcoe-rag-chatbot.json   # n8n workflow (credentials removed)
├── supabase/
│   └── setup.sql                # table + match_rag function
├── docs/                        # screenshots go here
├── .env.example                 # keys you need (do NOT commit real values)
├── .gitignore
├── LICENSE
└── README.md
```

## Setup

### Prerequisites
- An n8n instance (n8n Cloud or self-hosted)
- A Supabase project (free tier works)
- A Google Gemini API key from Google AI Studio
- A Google account with the knowledge-base PDF uploaded to Google Drive

### 1. Set up Supabase
1. Create a new Supabase project.
2. Open **SQL Editor**, paste the contents of `supabase/setup.sql`, and run it.
3. From **Project Settings → API**, copy the Project URL and the `service_role` key.

### 2. Import the workflow into n8n
1. In n8n, go to **Workflows → Import from File** and choose
   `workflows/mmcoe-rag-chatbot.json`.

### 3. Add credentials in n8n
Open each node with a warning icon and create the credential:

| Node(s)                                         | Credential              |
|-------------------------------------------------|-------------------------|
| Download file                                   | Google Drive OAuth2     |
| Supabase Vector Store, Supabase Vector Store1   | Supabase API (URL + service_role key) |
| Embeddings Google Gemini, Google Gemini Chat Model | Google Gemini (PaLM) API key |

### 4. Point it at your PDF
In the **Download file** node, select your knowledge-base PDF
(or paste its Google Drive file ID).

### 5. Ingest the knowledge base
Click **Execute workflow** on the manual trigger. Check the `rag` table in
Supabase — it should now contain rows with content and embeddings.

> Run ingestion only once per PDF version. Running it again inserts duplicate
> chunks; use `truncate table rag;` first if you need to re-ingest.

### 6. Chat
Open the **When chat message received** node and click **Open chat**, or
activate the workflow to get a public chat URL.

## Example questions
- What departments does MMCOE have?
- What facilities are available on campus?
- What is the admission process?

## Screenshots
### n8n workflow
![n8n rag model](n8n%20rag%20model.png)

### Chatbot demo
![Chatbot demo](chatbot.png)

### Supabase database
![Supabase](supabase.png)

## Future improvements
- Add a system prompt so the agent only answers MMCOE-related questions
- Add chat memory for follow-up questions
- Auto-ingest when the PDF in Google Drive is updated
- Embed the chat widget on a website

## License
MIT — see [LICENSE](LICENSE).
