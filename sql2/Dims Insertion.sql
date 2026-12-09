USE seer;
GO

-- 1) Populate Dim_Patient
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Patient (Patient_ID, Sex)
    SELECT DISTINCT 
        ISNULL([Patient_ID], 'Unknown'),
        ISNULL([Sex], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Patient Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 2) Populate Dim_Demographics
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Demographics (Age, Age_Group, Marital_Status, Area_Type, Household_Income)
    SELECT DISTINCT 
        ISNULL([Age], 'Unknown'),
        ISNULL([Age_Group], 'Unknown'),
        ISNULL([Marital_Status], 'Unknown'),
        ISNULL([Area_Type], 'Unknown'),
        ISNULL([Household_Income], 'Unknown')
    FROM[dbo].[seer_clean] ;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Demographics Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 3) Populate Dim_Cancer_Site
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Cancer_Site (
        Cancer_Site, Primary_Site_Code, Primary_Site_Name, 
        Young_Adult_Site, Childhood_Cancer_Group, Rare_Tumor_Group, Side_Of_Body
    )
    SELECT DISTINCT 
        ISNULL([Cancer_Site], 'Unknown'),
        ISNULL([Primary_Site_Code], 'Unknown'),
        ISNULL([Primary_Site_Name], 'Unknown'),
        ISNULL([Young_Adult_Site], 'Unknown'),
        ISNULL([Childhood_Cancer_Group], 'Unknown'),
        ISNULL([Rare_Tumor_Group], 'Unknown'),
        ISNULL([Side_Of_Body], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Cancer_Site Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 4) Populate Dim_Histology
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Histology (Histology_Type, Tumor_Type, Tumor_Behavior)
    SELECT DISTINCT 
        ISNULL([Histology_Type], 'Unknown'),
        ISNULL([Tumor_Type], 'Unknown'),
        ISNULL([Tumor_Behavior], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Histology Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 5) Populate Dim_Staging_Grade
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Staging_Grade (
        Stage, Summary_Grade, Grade_Clinical, Grade_Pathological, 
        EOD_T, EOD_N, EOD_M, EOD_Stage_Group
    )
    SELECT DISTINCT 
        ISNULL([Stage], 'Unknown'),
        ISNULL([Summary_Grade], 'Unknown'),
        ISNULL([Grade_Clinical], 'Unknown'),
        ISNULL([Grade_Pathological], 'Unknown'),
        ISNULL([EOD_T], 'Unknown'),
        ISNULL([EOD_N], 'Unknown'),
        ISNULL([EOD_M], 'Unknown'),
        ISNULL([EOD_Stage_Group], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Staging_Grade Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 6) Populate Dim_Treatment
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Treatment (
        Chemotherapy, Radiation, Lymph_Node_Surgery, Other_Site_Surgery, 
        Surgery_Status, Surgery_Radiation_Order, Systemic_Surgery_Order, Neoadjuvant_Response
    )
    SELECT DISTINCT 
        ISNULL([Chemotherapy], 'Unknown'),
        ISNULL([Radiation], 'Unknown'),
        ISNULL([Lymph_Node_Surgery], 'Unknown'),
        ISNULL([Other_Site_Surgery], 'Unknown'),
        ISNULL([Surgery_Status], 'Unknown'),
        ISNULL([Surgery_Radiation_Order], 'Unknown'),
        ISNULL([Systemic_Surgery_Order], 'Unknown'),
        ISNULL([Neoadjuvant_Response], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Treatment Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 7) Populate Dim_Biomarkers
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Biomarkers (Breast_Subtype, ER_Status, PR_Status, HER2_Status)
    SELECT DISTINCT 
        ISNULL([Breast_Subtype], 'Unknown'),
        ISNULL([ER_Status], 'Unknown'),
        ISNULL([PR_Status], 'Unknown'),
        ISNULL([HER2_Status], 'Unknown')
    FROM[dbo].[seer_clean] ;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Biomarkers Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 8) Populate Dim_Metastasis
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Metastasis (
        Mets_Bone, Mets_Brain, Mets_Liver, Mets_Lung, 
        Mets_Distant_Lymph_Node, Mets_Other
    )
    SELECT DISTINCT 
        ISNULL([Mets_Bone], 'Unknown'),
        ISNULL([Mets_Brain], 'Unknown'),
        ISNULL([Mets_Liver], 'Unknown'),
        ISNULL([Mets_Lung], 'Unknown'),
        ISNULL([Mets_Distant_Lymph_Node], 'Unknown'),
        ISNULL([Mets_Other], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Metastasis Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 9) Populate Dim_Outcome
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Outcome (Vital_Status, Cause_Of_Death, Survival_Months_Flag)
    SELECT DISTINCT 
        ISNULL([Vital_Status], 'Unknown'),
        ISNULL([Cause_Of_Death], 'Unknown'),
        ISNULL([Survival_Months_Flag], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Outcome Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

-- 10) Populate Dim_Record_Info
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Dim_Record_Info (Reporting_Source, Diagnosis_Method, Tumor_Order, Is_Primary_Tumor)
    SELECT DISTINCT 
        ISNULL([Reporting_Source], 'Unknown'),
        ISNULL([Diagnosis_Method], 'Unknown'),
        ISNULL([Tumor_Order], 'Unknown'),
        ISNULL([Is_Primary_Tumor], 'Unknown')
    FROM [dbo].[seer_clean];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Dim_Record_Info Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO