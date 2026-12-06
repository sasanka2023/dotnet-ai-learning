---
title: Vector Database
topic: Intro
source:
created: 2026-11-28
status: needs-work
last-reviewed: 2026-12-01
tags: []
---

  

# Title

  

## Summary
- instead search by value in database , we searching by meaning
- this didn't store data like in relational sql databases, this is using embedding for map the word to vectors and vectors are stores , differenct dimentional vector , 

> [!warning] Claude correction
> Two fixes for the line above:
> 1. A vector DB embeds whole **chunks of text** (a sentence or paragraph), not single words.
> 2. Vectors don't come in "different dimensions" inside one database. The embedding model fixes the size (e.g. 384), and every vector in one collection must have that same size. Different models give different sizes, and you can't mix them.

- similarity check using for the fetch data
  

> [!info] Claude addition
> What a vector DB stores for each item:
> - the **vector** (used to find it)
> - the **original chunk text** (what you later give to the LLM in RAG)
> - **metadata** (file name, page number, date...) for filtering
>
> Important rule: use the **same embedding model** for storing and for the search question. Vectors from different models are not comparable.

## Notes
- Embeding means - text world mapping to numberical value group called vectors in vector space they can be different dimentins have

> [!example] Claude example
> A vector is just a list of decimal numbers. With a 384-dimension model, the text `"dog"` becomes something like:
> ```csharp
> float[] dog = [0.12f, -0.53f, 0.88f, /* ... 381 more */];
> ```
> Texts with similar meaning get lists that point in a similar direction.

- dimentionality - a simple world can be used on different differnt context bcz in vector database stores meaning, a world can be used in different places according to these properties tone, formality ...

> [!warning] Claude correction
> Half right. **Right:** the same word can mean different things, and modern embedding models handle this. The vector depends on the whole sentence, so "bank" in "river bank" and "bank loan" gets different vectors.
> **Misleading:** dimensions are not named traits like "tone" or "formality". No single dimension means one thing. Meaning is spread across all the numbers together, and the model learned it. Nobody can say "dimension 17 = formality".

- ![[Pasted image 20261201182346.png]]

> [!info] Claude addition
> Your first diagram in short:
> - **Storage:** raw text -> embedding model -> vector -> saved in the vector DB.
> - **Retrieve:** user question -> same embedding model -> vector -> DB returns the nearest vectors -> **scoring** (threshold) removes weak ones.
>
> Chunk overlap is drawn on the retrieve side, but you decide it at **storage** time, when you cut the text into chunks before embedding. It only affects what you can retrieve later.

- but we need to score those data to match eaxct similar meaning data
- ![[Pasted image 20261201183155.png]]
 - this example explain why scoring important to similarity check

> [!example] Claude example
> Reading your second image:
> - Question A ("Can I take my company laptop to Florida") scores: 0.8, 0.4, 0.3. One clear winner.
> - Question B ("Does my company allow vacation to Florida?") scores: 0.7, 0.6, 0.5. Three close results, so it is less clear which one answers it.
>
> With a threshold of 0.5 (my number, not the image's), A keeps 1 result, B keeps 3. Without any threshold, the DB always returns the top-k results even when all of them are junk. A threshold lets you say "no good match found" instead of feeding junk to the LLM.

 - in sql data stored by row by row , but in vecotr db  data are sotred like chunks 
 - chunk overalp - 

> [!info] Claude addition
> **Chunking:** a long document (like the employee handbook PDF) is split into pieces, and each piece gets its own vector. One vector for a whole book would blur all meanings together, and small chunks give precise results.
> **Chunk overlap:** the end of one chunk is repeated at the start of the next, so a sentence cut at the boundary is not lost. In your third image: "Employee shall **not** request for time off on a holiday". If the cut falls right before "not", the next chunk reads "request for time off..." and the "not" is lost, so the meaning flips. Overlap keeps "not" in both chunks.

> [!example] Claude example
> Chunk size 500 characters, overlap 50:
> - chunk 1 = characters 0-500
> - chunk 2 = characters 450-950
> - chunk 3 = characters 900-1400
>
> Each chunk shares 50 characters with the one before. A common rule of thumb is 10-20% overlap, not a fixed rule.

 - ![[Pasted image 20261201183533.png]]

	Why do we need so many dimensions? Each dimension captures different aspects:
	• Tone (formal vs casual)
	• Context (work vs personal)
	• Formality level
	• Semantic category
	• And hundreds more subtle features!

> [!warning] Claude correction
> Same point as above: these are not real named dimensions. The model has no "tone slot" or "formality slot". More dimensions means more room to tell meanings apart, not a checklist of features. The "describing a person" analogy below is fine for intuition only.

	
	Think of it like describing a person:
	• 1D: Just height (not enough!)
	• 2D: Height + weight (better)
	• 384D: Everything from personality to preferences (complete picture!)
	
	Industry standard: 768-1536 dimensions for production systems.
	Our model (all-MiniLM-L6-v2): 384 dimensions - perfect balance!

> [!info] Claude addition
> The dimension count is set by the model you pick, and it is a trade-off: more dimensions can mean slightly better quality, but more storage and slower search. 384 for all-MiniLM-L6-v2 is correct. "768-1536" is only a rough range, and newer models can be larger. "Perfect balance" is the author's opinion, not a rule. I did not check current model docs, so verify the size for the model you actually use.

> [!example] Claude example
> Storage for 1 million chunks, with 4 bytes per number:
> - 384 dimensions: 384 x 4 = 1,536 bytes per vector, about 1.5 GB total
> - 1536 dimensions: 1536 x 4 = 6,144 bytes per vector, about 6 GB total
>
> This is only the vectors, without the chunk text, metadata or index.



How Semantic Search Works:
   1. Convert query to vector
   2. Compare with all document vectors
   3. Return most similar (highest cosine similarity)

> [!info] Claude addition
> Step 2 ("compare with all") is only literally true for small data. Big vector DBs use an **approximate nearest neighbor (ANN)** index (e.g. HNSW) to find close vectors without checking every one. It is slightly approximate but much faster. Usually you ask for the top-k closest (e.g. 5), then apply the score threshold.

   
📐 Cosine Similarity & Scoring:
   - Measures angle between vectors
   - Range: -1 (opposite) to 1 (identical)

> [!example] Claude example
> 2D toy example, query = (1, 1):
> - doc A = (2, 2): same direction, cosine = **1.0**
> - doc B = (1, 0): 45 degrees apart, cosine = about **0.71**
> - doc C = (-1, -1): opposite direction, cosine = **-1.0**
>
> Only the direction matters, not the length: A is twice as long but still scores 1.0. Real vectors work the same way, with 384+ numbers instead of 2.

   
📊 Scoring Thresholds (Configurable!):
   - 0.7+ = High confidence match
   - 0.5-0.7 = Good match
   - 0.3-0.5 = Moderate match
   - <0.3 = Filter out (too weak)

> [!warning] Claude correction
> Easy to misread: these bands (0.7 / 0.5 / 0.3) are example numbers, not universal. Scores depend on the embedding model and your data. With one model 0.6 can be a strong match, with another 0.8 can be average. A score is not a probability ("0.7" does not mean "70% sure"). Choose your threshold by testing real questions against your own documents.

   


## Questions

> [!question] Claude question
> 1. In your third image, "scalable" and "prototype" are written above ChromaDB and Pinecone, but the arrows are hard to read. Which one did the video say is which? Please confirm from the video, not from me.
> 2. The `# Title` heading and the `source:` field are still empty. Where did these notes come from, and what should the title be?