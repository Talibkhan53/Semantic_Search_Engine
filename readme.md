# Semantic Search Engine — Vector Retrieval API

A standalone semantic search service built using Python, FastAPI, Sentence Transformers, and ChromaDB.

The project implements document indexing, embedding generation, persistent vector storage, and similarity-based retrieval through REST APIs.

It is designed to work independently and can also serve as the retrieval infrastructure for larger AI applications such as Retrieval-Augmented Generation (RAG) systems.

## Overview

Traditional keyword search relies on matching words or phrases.

Semantic search uses dense vector embeddings to represent the meaning of text, allowing the system to retrieve relevant content even when the query and document use different wording.

This project implements a complete document retrieval pipeline using a persistent ChromaDB collection.

## Features

- **Document Indexing:** Index text documents through a REST API.
- **Text Chunking:** Split documents into overlapping word-based chunks.
- **Embedding Generation:** Generate dense embeddings using Sentence Transformers.
- **Persistent Vector Storage:** Store document chunks and embeddings in ChromaDB.
- **Semantic Retrieval:** Retrieve relevant chunks through vector similarity.
- **Document Management:** Retrieve document information and delete indexed documents.
- **Incremental Indexing:** Use SHA-256 content hashes to identify unchanged documents.
- **Document Updates:** Replace existing chunks when document content changes.
- **Metadata Filtering:** Filter retrieval using document IDs and user IDs.
- **Configurable Retrieval:** Support Top-K results, minimum similarity scores, and grouping by document.
- **API Authentication:** Optional API-key authentication through the `X-API-Key` header.
- **Health Monitoring:** Check the availability of the embedding model and vector database.

## Architecture

```text
                 Document
                     |
                     v
              FastAPI Endpoint
                     |
                     v
               SearchEngine
                     |
              +------+------+
              |             |
              v             v
           Chunker       Content Hash
              |
              v
           Embedder
              |
              v
          ChromaDB
              |
       Persistent Storage


              User Query
                  |
                  v
            FastAPI /search
                  |
                  v
             SearchEngine
                  |
                  v
            Query Embedding
                  |
                  v
          ChromaDB Similarity
                  |
                  v
           Metadata Filtering
                  |
                  v
             Result Ranking
                  |
                  v
             SearchResponse
```

## How It Works

### 1. Document Indexing

The client sends a document containing:

- Document ID
- Filename
- Text content
- Optional user ID

The SearchEngine calculates a SHA-256 content hash.

If the document content has not changed, the indexing operation returns an `unchanged` status without generating new embeddings.

If the content has changed, the previous chunks are replaced with the newly generated chunks.

### 2. Text Chunking

The Chunker splits text using a word-level sliding-window approach.

Default configuration:

| Parameter | Value |
|---|---:|
| Chunk Size | 150 words |
| Chunk Overlap | 30 words |
| Step Size | 120 words |

Overlapping chunks preserve some context between consecutive sections.

### 3. Embedding Generation

The Embedder uses:

`all-MiniLM-L6-v2`

through Sentence Transformers.

The model produces 384-dimensional text embeddings.

Document embeddings are generated in batches, with normalized embeddings enabled for document vectors.

### 4. Vector Storage

ChromaDB is used as the persistent vector database.

The implementation uses:

- `PersistentClient`
- A configurable collection name
- Cosine-distance HNSW configuration
- Document and chunk metadata
- Document-specific identifiers

Each chunk stores metadata such as:

- Document ID
- Filename
- Chunk index
- Content hash
- User ID

### 5. Semantic Search

When a query arrives:

1. Validate the query.
2. Generate a query embedding.
3. Search the ChromaDB collection.
4. Apply optional document and user filters.
5. Convert cosine distance into a similarity score.
6. Apply the minimum score threshold.
7. Optionally group results by document.
8. Return the highest-ranked results.

## Technology Stack

| Component | Technology |
|---|---|
| Language | Python |
| API Framework | FastAPI |
| ASGI Server | Uvicorn |
| Embedding Model | Sentence Transformers |
| Model | all-MiniLM-L6-v2 |
| Vector Database | ChromaDB |
| Numerical Operations | NumPy |
| Configuration | Pydantic Settings |
| API Security | API Key Authentication |

## Project Structure

```text
Semantic_Search_Engine/
│
├── app/
│   ├── api/
│   │   └── routes/
│   │       ├── dependencies.py
│   │       ├── documents.py
│   │       ├── health.py
│   │       └── search.py
│   │
│   ├── Chunking/
│   │   └── chunking.py
│   │
│   ├── Embeddings/
│   │   └── embedding.py
│   │
│   ├── Services/
│   │   └── search_engine.py
│   │
│   ├── VectorStore/
│   │   └── vector_store.py
│   │
│   ├── config.py
│   ├── schema.py
│   ├── security.py
│   └── main.py
│
├── Chromadb/
├── Samples/
├── Tests/
├── chroma_data/
├── requirements.txt
└── README.md
```

## Requirements

- Python 3.10+
- ChromaDB
- FastAPI
- Uvicorn
- Sentence Transformers
- Pydantic Settings
- NumPy

The embedding model may be downloaded automatically during the first execution, requiring an internet connection.

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/Talibkhan53/Semantic_Search_Engine.git

cd Semantic_Search_Engine
```

### 2. Create a virtual environment

```bash
python -m venv .venv
```

Activate it on Windows:

```powershell
.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure environment variables

Create a `.env` file in the project root:

```env
CHROMA_PATH=./chroma_data
COLLECTION_NAME=documents
EMBEDDING_MODEL=all-MiniLM-L6-v2

CHUNK_SIZE=150
CHUNK_OVERLAP=30

API_KEY=your-secret-api-key
MAX_TEXT_CHARS=2000000
```

The API key is optional. If it is empty, API-key authentication is disabled.

### 5. Run the API

From the repository root:

```bash
python -m uvicorn app.main:app --reload
```

The API will be available at:

http://127.0.0.1:8000

## API Documentation

FastAPI provides interactive API documentation through Swagger UI:

http://127.0.0.1:8000/docs

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Check model and ChromaDB availability |
| POST | `/documents` | Index or update a document |
| GET | `/documents/{document_id}` | Retrieve document information |
| DELETE | `/documents/{document_id}` | Delete a document and its chunks |
| POST | `/search` | Perform semantic search |

### 1. Health Check

```http
GET /health
```

Example response:

```json
{
  "status": "ok",
  "chroma": "ok",
  "model": "all-MiniLM-L6-v2",
  "chunks": 12
}
```

The chunk count and model name reflect the active search engine.

### 2. Index a Document

```http
POST /documents
```

Example request:

```json
{
  "document_id": "python_guide",
  "file_name": "python.txt",
  "text": "Python is a high-level programming language."
}
```

Example response:

```json
{
  "document_id": "python_guide",
  "file_name": "python.txt",
  "chunks": 1,
  "status": "indexed"
}
```

Possible indexing statuses:

- `indexed` — New document indexed.
- `updated` — Existing document content updated.
- `unchanged` — Identical content already exists.

### 3. Retrieve Document Information

```http
GET /documents/python_guide
```

Returns document metadata, including its filename, chunk count, and optional user ID.

### 4. Search Documents

```http
POST /search
```

Example request:

```json
{
  "query": "What is Python programming?",
  "top_k": 3,
  "min_score": 0.2
}
```

Example response:

```json
{
  "query": "What is Python programming?",
  "count": 1,
  "results": [
    {
      "document_id": "python_guide",
      "file_name": "python.txt",
      "chunk_index": 0,
      "text": "Python is a high-level programming language.",
      "score": 0.85
    }
  ]
}
```

The response above illustrates the schema; actual similarity scores depend on the indexed content and query.

Additional search parameters:

| Parameter | Purpose |
|---|---|
| `top_k` | Maximum number of results |
| `min_score` | Minimum similarity score |
| `document_ids` | Restrict search to selected documents |
| `user_id` | Restrict search to a user |
| `group_by_document` | Return the best matching chunk per document |

### 5. Delete a Document

```http
DELETE /documents/python_guide
```

Deletes the indexed chunks belonging to the specified document.

## API Authentication

The service supports optional API-key authentication.

Configure:

```env
API_KEY=your-secret-api-key
```

Send the key through the request header:

```http
X-API-Key: your-secret-api-key
```

When no API key is configured, authentication is disabled. Do not expose an unprotected instance to untrusted networks.

## Integration with DocuMindV2

Semantic Search Engine also acts as the retrieval backend for DocuMindV2.

The responsibilities are separated:

**Semantic Search Engine**
- Document indexing
- Text chunking
- Embedding generation
- ChromaDB persistence
- Semantic retrieval
- Search API

**DocuMindV2**
- File upload and loading
- Document management
- Context construction
- Prompt generation
- LLM interaction
- Question answering and summarization

This separation makes the retrieval service reusable across different AI applications.

Related repository:

https://github.com/Talibkhan53/DocuMindV2

## Current Limitations

- Document ingestion currently accepts extracted text rather than directly parsing uploaded files.
- No built-in PDF or CSV file parser exists in this service.
- Chunking is word-based rather than token-based.
- Retrieval uses dense vector similarity without a hybrid keyword search or reranker.
- Similarity scores are not guarantees of semantic correctness.
- API-key authentication is optional and does not provide a complete multi-user authorization system.
- Automated retrieval benchmarks have not yet been established.

## Future Improvements

- Hybrid search combining keyword and vector retrieval.
- Cross-encoder reranking.
- Retrieval evaluation using Recall@K and MRR.
- Improved metadata filtering.
- Token-aware chunking strategies.
- Batch indexing optimizations.
- Automated API and integration testing.
- Docker deployment and service monitoring.

## Author

**Mohd Abu Talib Khan**

GitHub: https://github.com/Talibkhan53

---

Built to explore semantic search, vector databases, embedding models, and the retrieval infrastructure behind modern RAG applications.