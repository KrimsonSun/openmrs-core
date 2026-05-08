# Fuzzy Deduplication (模糊查重) UML

This file contains two Mermaid diagrams illustrating the fuzzy deduplication mechanism in OpenMRS: one for the business logic flow and one for the code-level system model.

## 1. 严格的业务逻辑时序图 (Strict Business Logic Workflow)

这个时序图展示了在前端 UI 录入患者信息时，系统是如何实现“无感知”的模糊查重并由人工做出最终决策的。

```mermaid
sequenceDiagram
    title Fuzzy Deduplication Business Logic (实时模糊查重逻辑)
    actor Clerk as Registration Clerk
    participant UI as Frontend UI
    participant API as REST API Gateway
    participant Service as PatientService
    participant Lucene as Lucene Search Engine

    Clerk->>UI: Input Name (e.g., "John S")
    UI->>API: GET /patient?q="John S" (Debounced)
    API->>Service: getPatients("John S")
    Service->>Lucene: Query(Name, Attributes)
    Lucene-->>Service: Ranked Candidate List (Boosted Results)
    Service-->>API: List<Patient> (Sorted by Similarity)
    API-->>UI: JSON Response

    alt High Similarity Records Found
        UI->>Clerk: Warning: "Found similar patients"
        Clerk->>UI: Click to view similar patient details
        alt Confirmed as Existing Patient
            Clerk->>UI: Cancel Registration, Go to Patient Dashboard
            UI-->>Clerk: Load Dashboard
        else Confirmed as Different Person (Same Name)
            Clerk->>UI: Ignore Warning, Continue Data Entry
        end
    else No Similar Records
        UI->>Clerk: No Prompt, Continue Entry
    end
```

## 2. 针对代码的系统模型图 (Code-Level System Model)

这个类图展示了后台 Java 代码中处理模糊搜索的核心组件及其依赖关系。

```mermaid
classDiagram
    title Fuzzy Search Code-Level System Model

    class PatientService {
        <<interface>>
        +getPatients(query: String) List~Patient~
        +savePatient(patient: Patient) Patient
    }

    class PatientServiceImpl {
        -PatientDAO dao
        +getPatients(query: String) List~Patient~
    }

    class PatientDAO {
        <<interface>>
        +getPatients(query: String, start: int, length: int) List~Patient~
    }

    class HibernatePatientDAO {
        -SessionFactory sessionFactory
        -SearchSessionFactory searchSessionFactory
        +getPatients(...)
        -findPatients(...)
        -getPatientIdentifierSearchPredicate()
    }

    class SearchQueryUnique {
        +search(session, query) List
    }
    
    class SearchPredicateFactory {
        +bool()
        +simpleQueryString()
        +match()
    }

    class MariaDB {
        <<database>>
    }
    class Lucene_Indexes {
        <<database>>
    }

    %% Relationships
    PatientService <|.. PatientServiceImpl : implements
    PatientServiceImpl --> PatientDAO : uses
    PatientDAO <|.. HibernatePatientDAO : implements

    HibernatePatientDAO --> SearchQueryUnique : builds query
    SearchQueryUnique --> SearchPredicateFactory : generates queries

    %% DB connections
    HibernatePatientDAO ..> MariaDB : Basic CRUD (savePatient)
    SearchQueryUnique ..> Lucene_Indexes : Full-Text Search (findPatients)

    note for HibernatePatientDAO "findPatients() is core.\nQueries PatientIdentifier,\nPersonName, PersonAttribute\nwith different Boost scores."
```
