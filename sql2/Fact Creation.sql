CREATE TABLE dbo.Fact_Tumor_Diagnosis (
    Diagnosis_Key         BIGINT IDENTITY(1,1) NOT NULL,

    -- Foreign keys (default -1 = Unknown member)
    Patient_Key           INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Patient(Patient_Key),
    Demographics_Key      INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Demographics(Demographics_Key),
    Cancer_Site_Key       INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Cancer_Site(Cancer_Site_Key),
    Histology_Key         INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Histology(Histology_Key),
    Staging_Grade_Key     INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Staging_Grade(Staging_Grade_Key),
    Treatment_Key         INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Treatment(Treatment_Key),
    Biomarker_Key         INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Biomarkers(Biomarker_Key),
    Metastasis_Key        INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Metastasis(Metastasis_Key),
    Outcome_Key           INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Outcome(Outcome_Key),
    Record_Info_Key       INT      NOT NULL DEFAULT -1 REFERENCES dbo.Dim_Record_Info(Record_Info_Key),


    Diagnosis_Year        INT Not Null ,
    Follow_UP_Year        int Not Null,
    Age_Years             TINYINT  NULL, 
    Tumor_Size_MM         SMALLINT NULL,
    Tumor_Size_Summary_MM SMALLINT NULL,
    Nodes_Examined        TINYINT  NULL,
    Nodes_Positive        TINYINT  NULL,
    Days_To_Treatment     INT      NULL,
    Survival_Months       SMALLINT NULL,
    Survival_Days         INT      NULL,
    Total_Tumors          TINYINT  NULL,
    Total_Benign_Tumors   TINYINT  NULL,
    Record_Number         SMALLINT NULL,

    CONSTRAINT PK_Fact_Tumor_Diagnosis PRIMARY KEY NONCLUSTERED (Diagnosis_Key)
);
GO








BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Fact_Tumor_Diagnosis (
        Patient_Key, Demographics_Key,  Cancer_Site_Key, Histology_Key,
        Staging_Grade_Key, Treatment_Key,  Biomarker_Key, Metastasis_Key,
        Outcome_Key,  Record_Info_Key,  Diagnosis_Year, follow_up_year,
        Tumor_Size_MM, Tumor_Size_Summary_MM,  Nodes_Examined, Nodes_Positive,
        Days_To_Treatment, Survival_Months,Survival_Days, Total_Tumors,  Total_Benign_Tumors, Record_Number )
SELECT 
     ISNULL(p.Patient_Key, -1) AS Patient_Key,
     ISNULL(d.Demographics_Key, -1) AS Demographics_Key,
     ISNULL(cs.Cancer_Site_Key, -1) AS Cancer_Site_Key,
     ISNULL(h.Histology_Key, -1) AS Histology_Key,
     ISNULL(sg.Staging_Grade_Key, -1) AS Staging_Grade_Key,
     ISNULL(t.Treatment_Key, -1) AS Treatment_Key,
     ISNULL(b.Biomarker_Key, -1) AS Biomarker_Key,
     ISNULL(m.Metastasis_Key, -1) AS Metastasis_Key,
     ISNULL(o.Outcome_Key, -1) AS Outcome_Key,
     ISNULL(r.Record_Info_Key, -1) AS Record_Info_Key,
     ISNULL(f.[diagnosis_year], 0) AS Diagnosis_Year,
     ISNULL(f.[follow_up_year], 0) AS Follow_Up_Year,
     f.[tumor_size_mm],
     f.[tumor_size_summary_mm],
     f.[nodes_examined],
     f.[nodes_positive],
     f.[days_to_treatment],
     f.[survival_months],
     f.[survival_days],
     f.[total_tumors],
     f.[total_benign_tumors],
     f.[record_number]
FROM  [dbo].[seer_clean] f
LEFT JOIN dbo.Dim_Patient p 
     ON f.[patient_id] = p.[Patient_ID] 
    AND f.[sex] = p.[Sex]
LEFT JOIN dbo.Dim_Demographics d 
     ON f.[age_group] = d.[Age_Group] 
    AND f.[marital_status] = d.[Marital_Status] 
    AND f.[area_type] = d.[Area_Type] 
    AND f.[household_income] = d.[Household_Income]
    AND f.[age] = d.[Age]
LEFT JOIN dbo.Dim_Cancer_Site cs 
     ON ISNULL(f.[cancer_site], 'Unknown') = cs.[Cancer_Site] 
    AND ISNULL(f.[primary_site_code], 'Unknown') = cs.[Primary_Site_Code]
    AND ISNULL(f.[primary_site_name], 'Unknown') = cs.[Primary_Site_Name]
    AND ISNULL(f.[young_adult_site], 'Unknown') = cs.[Young_Adult_Site]
    AND ISNULL(f.[childhood_cancer_group], 'Unknown') = cs.[Childhood_Cancer_Group]
    AND ISNULL(f.[rare_tumor_group], 'Unknown') = cs.[Rare_Tumor_Group]
    AND ISNULL(f.[side_of_body], 'Unknown') = cs.[Side_Of_Body]
LEFT JOIN dbo.Dim_Histology h 
     ON ISNULL(f.[histology_type], 'Unknown') = h.[Histology_Type] 
    AND ISNULL(f.[tumor_type], 'Unknown') = h.[Tumor_Type] 
    AND ISNULL(f.[tumor_behavior], 'Unknown') = h.[Tumor_Behavior]
LEFT JOIN dbo.Dim_Staging_Grade sg 
     ON ISNULL(f.[stage], 'Unknown') = sg.[Stage] 
    AND ISNULL(f.[summary_grade], 'Unknown') = sg.[Summary_Grade] 
    AND ISNULL(f.[grade_clinical], 'Unknown') = sg.[Grade_Clinical]
    AND ISNULL(f.[grade_pathological], 'Unknown') = sg.[Grade_Pathological]
    AND ISNULL(f.[eod_t], 'Unknown') = sg.[EOD_T] 
    AND ISNULL(f.[eod_n], 'Unknown') = sg.[EOD_N] 
    AND ISNULL(f.[eod_m], 'Unknown') = sg.[EOD_M]
    AND ISNULL(f.[eod_stage_group], 'Unknown') = sg.[EOD_Stage_Group]
LEFT JOIN dbo.Dim_Treatment t 
     ON ISNULL(f.[chemotherapy], 'Unknown') = t.[Chemotherapy] 
    AND ISNULL(f.[radiation], 'Unknown') = t.[Radiation]
    AND ISNULL(f.[lymph_node_surgery], 'Unknown') = t.[Lymph_Node_Surgery]
    AND ISNULL(f.[other_site_surgery], 'Unknown') = t.[Other_Site_Surgery]
    AND ISNULL(f.[surgery_status], 'Unknown') = t.[Surgery_Status]
    AND ISNULL(f.[surgery_radiation_order], 'Unknown') = t.[Surgery_Radiation_Order]
    AND ISNULL(f.[systemic_surgery_order], 'Unknown') = t.[Systemic_Surgery_Order]
    AND ISNULL(f.[neoadjuvant_response], 'Unknown') = t.[Neoadjuvant_Response]
LEFT JOIN dbo.Dim_Biomarkers b 
     ON ISNULL(f.[breast_subtype], 'Unknown') = b.[Breast_Subtype] 
    AND ISNULL(f.[er_status], 'Unknown') = b.[ER_Status] 
    AND ISNULL(f.[pr_status], 'Unknown') = b.[PR_Status] 
    AND ISNULL(f.[her2_status], 'Unknown') = b.[HER2_Status]
LEFT JOIN dbo.Dim_Metastasis m 
     ON ISNULL(f.[mets_bone], 'Unknown') = m.[Mets_Bone] 
    AND ISNULL(f.[mets_brain], 'Unknown') = m.[Mets_Brain] 
    AND ISNULL(f.[mets_liver], 'Unknown') = m.[Mets_Liver] 
    AND ISNULL(f.[mets_lung], 'Unknown') = m.[Mets_Lung]
    AND ISNULL(f.[mets_distant_lymph_node], 'Unknown') = m.[Mets_Distant_Lymph_Node]
    AND ISNULL(f.[mets_other], 'Unknown') = m.[Mets_Other]
LEFT JOIN dbo.Dim_Outcome o 
     ON ISNULL(f.[vital_status], 'Unknown') = o.[Vital_Status] 
    AND ISNULL(f.[cause_of_death], 'Unknown') = o.[Cause_Of_Death]
    AND ISNULL(f.[survival_months_flag], 'Unknown') = o.[Survival_Months_Flag]
LEFT JOIN dbo.Dim_Record_Info r 
     ON ISNULL(f.[reporting_source], 'Unknown') = r.[Reporting_Source] 
    AND ISNULL(f.[diagnosis_method], 'Unknown') = r.[Diagnosis_Method]
    AND ISNULL(f.[tumor_order], 'Unknown') = r.[Tumor_Order]
    AND ISNULL(f.[is_primary_tumor], 'Unknown') = r.[Is_Primary_Tumor];

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 
        'Fact_Tumor_Diagnosis Insert' AS Failed_Step,
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage,
        ERROR_LINE() AS ErrorLine;
END CATCH;
GO

Drop Table [dbo].[seer_clean]