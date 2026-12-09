USE seer;
GO

-- 1) DIMENSIONS

CREATE TABLE dbo.Dim_Patient (
    Patient_Key INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Patient PRIMARY KEY,
    Patient_ID  VARCHAR(20) NOT NULL,
    Sex         VARCHAR(10) NOT NULL DEFAULT 'Unknown'
);
CREATE UNIQUE NONCLUSTERED INDEX UX_Dim_Patient_ID ON dbo.Dim_Patient(Patient_ID);
GO

-- Demographics AT DIAGNOSIS (can change between tumors of the same patient)
CREATE TABLE dbo.Dim_Demographics (
    Demographics_Key INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Demographics PRIMARY KEY,
    Age              varchar(10) Not null DEFAULT 'Unknown',
    Age_Group        VARCHAR(30)  NOT NULL DEFAULT 'Unknown',
    Marital_Status   NVARCHAR(50)  NOT NULL DEFAULT 'Unknown',
    Area_Type        VARCHAR(150) NOT NULL DEFAULT 'Unknown',
    Household_Income INT NOT NULL DEFAULT 'Unknown'
);

-- Anatomical site
CREATE TABLE dbo.Dim_Cancer_Site (
    Cancer_Site_Key           INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Cancer_Site PRIMARY KEY,
    Cancer_Site               NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Primary_Site_Code         VARCHAR(10)  NOT NULL DEFAULT 'Unknown',
    Primary_Site_Name         NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Young_Adult_Site          NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Childhood_Cancer_Group    VARCHAR(150) NOT NULL DEFAULT 'Unknown',
    Rare_Tumor_Group          NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Side_Of_Body              NVARCHAR(100)  NOT NULL DEFAULT 'Unknown'
);

-- Tumor type / histology / behavior
CREATE TABLE dbo.Dim_Histology (
    Histology_Key  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Histology PRIMARY KEY,
    Histology_Type VARCHAR(10) NOT NULL DEFAULT 'Unknown',
    Tumor_Type     NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Tumor_Behavior NVARCHAR(30)  NOT NULL DEFAULT 'Unknown'
);

-- Stage & grade
CREATE TABLE dbo.Dim_Staging_Grade (
    Staging_Grade_Key  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Staging_Grade PRIMARY KEY,
    Stage              NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Summary_Grade      NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    Grade_Clinical     NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    Grade_Pathological NVARCHAR(80) NOT NULL DEFAULT 'Unknown',
    EOD_T              NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    EOD_N              NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    EOD_M              NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    EOD_Stage_Group    NVARCHAR(50) NOT NULL DEFAULT 'Unknown'
);

-- Treatment
CREATE TABLE dbo.Dim_Treatment (
    Treatment_Key          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Treatment PRIMARY KEY,
    Chemotherapy           NVARCHAR(50)  NOT NULL DEFAULT 'Unknown',
    Radiation              NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Lymph_Node_Surgery     VARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Other_Site_Surgery     NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Surgery_Status         NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Surgery_Radiation_Order NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Systemic_Surgery_Order VARCHAR(150) NOT NULL DEFAULT 'Unknown',
    Neoadjuvant_Response   NVARCHAR(150) NOT NULL DEFAULT 'Unknown'
);

-- Biomarkers (breast cancer)
CREATE TABLE dbo.Dim_Biomarkers (
    Biomarker_Key  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Biomarkers PRIMARY KEY,
    Breast_Subtype NVARCHAR(80) NOT NULL DEFAULT 'Unknown',
    ER_Status      NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    PR_Status      NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    HER2_Status    NVARCHAR(50) NOT NULL DEFAULT 'Unknown'
);

-- Metastasis flags (junk dimension)
CREATE TABLE dbo.Dim_Metastasis (
    Metastasis_Key          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Metastasis PRIMARY KEY,
    Mets_Bone               VARCHAR(30) NOT NULL DEFAULT 'Unknown',
    Mets_Brain              VARCHAR(30) NOT NULL DEFAULT 'Unknown',
    Mets_Liver              VARCHAR(30) NOT NULL DEFAULT 'Unknown',
    Mets_Lung               VARCHAR(30) NOT NULL DEFAULT 'Unknown',
    Mets_Distant_Lymph_Node NVARCHAR(50) NOT NULL DEFAULT 'Unknown',
    Mets_Other              NVARCHAR(100) NOT NULL DEFAULT 'Unknown'
);
-- Outcome / cause of death (Is_Dead is derived from Vital_Status in the ETL)
CREATE TABLE dbo.Dim_Outcome (
    Outcome_Key           INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Outcome PRIMARY KEY,
    Vital_Status          NVARCHAR(50)  NOT NULL DEFAULT 'Unknown',
    Cause_Of_Death        NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Survival_Months_Flag  NVARCHAR(100) NOT NULL DEFAULT 'Unknown'
);

-- Record descriptors (how the record was reported / confirmed / sequenced)
CREATE TABLE dbo.Dim_Record_Info (
    Record_Info_Key  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Record_Info PRIMARY KEY,
    Reporting_Source NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Diagnosis_Method NVARCHAR(100) NOT NULL DEFAULT 'Unknown',
    Tumor_Order      NVARCHAR(50)  NOT NULL DEFAULT 'Unknown',
    Is_Primary_Tumor VARCHAR(10)  NOT NULL DEFAULT 'Unknown'
);
