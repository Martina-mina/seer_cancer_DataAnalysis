-- 1. Indexes على المفاتيح الأجنبية في جدول الفاكت (Fact_Tumor_Diagnosis) لتسريع الـ Joins
CREATE NONCLUSTERED INDEX IX_Fact_Patient_Key ON dbo.Fact_Tumor_Diagnosis(Patient_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Demographics_Key ON dbo.Fact_Tumor_Diagnosis(Demographics_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Cancer_Site_Key ON dbo.Fact_Tumor_Diagnosis(Cancer_Site_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Histology_Key ON dbo.Fact_Tumor_Diagnosis(Histology_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Staging_Grade_Key ON dbo.Fact_Tumor_Diagnosis(Staging_Grade_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Treatment_Key ON dbo.Fact_Tumor_Diagnosis(Treatment_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Biomarker_Key ON dbo.Fact_Tumor_Diagnosis(Biomarker_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Metastasis_Key ON dbo.Fact_Tumor_Diagnosis(Metastasis_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Outcome_Key ON dbo.Fact_Tumor_Diagnosis(Outcome_Key);
CREATE NONCLUSTERED INDEX IX_Fact_Record_Info_Key ON dbo.Fact_Tumor_Diagnosis(Record_Info_Key);

-- 2. Indexes على الأعمدة الزمنية في جدول الفاكت لتسريع الفلترة بالسنوات
CREATE NONCLUSTERED INDEX IX_Fact_Diagnosis_Year ON dbo.Fact_Tumor_Diagnosis(Diagnosis_Year);
CREATE NONCLUSTERED INDEX IX_Fact_Follow_Up_Year ON dbo.Fact_Tumor_Diagnosis(Follow_Up_Year);

-- 3. Indexes على الأعمدة الأكثر استخداماً في الفلترة داخل جداول الأبعاد (Dimensions)
CREATE NONCLUSTERED INDEX IX_Dim_Cancer_Site_Name ON dbo.Dim_Cancer_Site(Cancer_Site);
CREATE NONCLUSTERED INDEX IX_Dim_Staging_Grade_Stage ON dbo.Dim_Staging_Grade(Stage);
CREATE NONCLUSTERED INDEX IX_Dim_Patient_Sex ON dbo.Dim_Patient(Sex);
CREATE NONCLUSTERED INDEX IX_Dim_Demographics_AgeGroup ON dbo.Dim_Demographics(Age_Group);
GO




CREATE TABLE dbo.DW_Audit_Log (
    Audit_ID INT IDENTITY(1,1) PRIMARY KEY,
    Action_Name VARCHAR(50) NOT NULL,
    Table_Name VARCHAR(100) NOT NULL,
    Rows_Affected INT NULL,
    Execution_Time DATETIME NOT NULL DEFAULT GETDATE(),
    Database_User VARCHAR(100) NOT NULL DEFAULT SYSTEM_USER
);
GO


CREATE TRIGGER TR_Fact_Tumor_Diagnosis_Audit
ON dbo.Fact_Tumor_Diagnosis
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.DW_Audit_Log (Action_Name, Table_Name, Rows_Affected)
    SELECT 
        'INSERT',
        'Fact_Tumor_Diagnosis',
        COUNT(*)
    FROM inserted;
END;
GO

-- Indexes for Dimension Tables (Composite Keys for JOINs)

CREATE NONCLUSTERED INDEX IX_Dim_Patient_Joins 
ON dbo.Dim_Patient ([Patient_ID], [Sex]);

CREATE NONCLUSTERED INDEX IX_Dim_Demo_Joins 
ON dbo.Dim_Demographics ([Age_Group], [Marital_Status], [Area_Type], [Household_Income], [Age]);

CREATE NONCLUSTERED INDEX IX_Dim_CancerSite_Joins 
ON dbo.Dim_Cancer_Site ([Cancer_Site], [Primary_Site_Code]);

CREATE NONCLUSTERED INDEX IX_Dim_Histology_Joins 
ON dbo.Dim_Histology ([Histology_Type], [Tumor_Type], [Tumor_Behavior]);

CREATE NONCLUSTERED INDEX IX_Dim_Staging_Joins 
ON dbo.Dim_Staging_Grade ([Stage], [Summary_Grade], [EOD_T], [EOD_N], [EOD_M]);

CREATE NONCLUSTERED INDEX IX_Dim_Treatment_Joins 
ON dbo.Dim_Treatment ([Chemotherapy], [Radiation], [Surgery_Status]);

CREATE NONCLUSTERED INDEX IX_Dim_Biomarkers_Joins 
ON dbo.Dim_Biomarkers ([Breast_Subtype], [ER_Status], [PR_Status], [HER2_Status]);

CREATE NONCLUSTERED INDEX IX_Dim_Metastasis_Joins 
ON dbo.Dim_Metastasis ([Mets_Bone], [Mets_Brain], [Mets_Liver], [Mets_Lung]);

CREATE NONCLUSTERED INDEX IX_Dim_Outcome_Joins 
ON dbo.Dim_Outcome ([Vital_Status], [Cause_Of_Death]);

CREATE NONCLUSTERED INDEX IX_Dim_RecordInfo_Joins 
ON dbo.Dim_Record_Info ([Reporting_Source], [Diagnosis_Method]);
GO