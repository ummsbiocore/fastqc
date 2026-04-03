### Inputs:

#### a) **Samplesheet CSV File (Optional):**
- The samplesheet must have the following required column headers:
  - `name`
  - `file1`
  - `file2`

- Example of a valid samplesheet:

| name          | file1                         | file2                         |
|---------------|-------------------------------|-------------------------------|
| control_rep1  | gs://mybucket/test_R1.fq.gz   | gs://mybucket/test_R2.fq.gz   |
| control_rep2  | gs://mybucket/test.fq.gz      |                               |

- **Note:** If you choose to use a samplesheet CSV file, you must select **"mate"** as **"single"**.

---

#### b) **Reads (Collection):**
- If you choose to create a collection for your input files, ensure you select the appropriate **"mate"** setting based on your library layout:
  - **"single"** for single-end reads
  - **"pair"** for paired-end reads

