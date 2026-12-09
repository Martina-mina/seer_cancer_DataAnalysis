-- 1. عدد المرضى المختلفين
SELECT COUNT(DISTINCT Patient_ID) AS Total_Unique_Patients 
FROM dbo.Dim_Patient;

-- 2. إيه أقل وأعلى سنة تشخيص موجودة في الداتا من حيث عدد المرضي
SELECT 
    Diagnosis_Year,
    COUNT(*) AS Patient_Count
FROM dbo.Fact_Tumor_Diagnosis
GROUP BY Diagnosis_Year
ORDER BY Patient_Count DESC;

-- 3. أنواع السرطان الموجودة في عمود Cancer_Site
SELECT DISTINCT Cancer_Site 
FROM dbo.Dim_Cancer_Site
ORDER BY Cancer_Site;

-- 4. عدد المرضى في كل فئة عمرية
SELECT 
    d.Age_Group,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Demographics d ON f.Demographics_Key = d.Demographics_Key
GROUP BY d.Age_Group
ORDER BY Total_Cases DESC;

-- 5. عدد السجلات للذكور والإناث
SELECT 
    p.Sex,
    COUNT(f.Diagnosis_Key) AS Total_Records
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Patient p ON f.Patient_Key = p.Patient_Key
GROUP BY p.Sex;

-- 6. أكثر 7 أنواع سرطان انتشارا
SELECT TOP 7 
    cs.Cancer_Site,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY cs.Cancer_Site
ORDER BY Total_Cases DESC;

-- 7. المرضي اللي ليهم سجلات متكررة و عدد التكرارات
SELECT 
    p.Patient_ID,
    p.Sex,
    COUNT(f.Patient_Key) AS Total_Records_Per_Patient,
    COUNT(DISTINCT f.Diagnosis_Year) AS Unique_Diagnosis_Years,
    MIN(f.Diagnosis_Year) AS First_Diagnosis_Year,
    MAX(f.Diagnosis_Year) AS Latest_Diagnosis_Year
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Patient p ON f.Patient_Key = p.Patient_Key
GROUP BY p.Patient_ID, p.Sex
HAVING COUNT(f.Patient_Key) > 1 -- المرضى اللي عندهم أكتر من سجل أو ورم
ORDER BY Total_Records_Per_Patient DESC;

-- 8. أكثر أنواع السرطان انتشارًا بين الذكور
SELECT TOP 5 
    cs.Cancer_Site,
    COUNT(f.Diagnosis_Key) AS Male_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Patient p ON f.Patient_Key = p.Patient_Key
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
WHERE p.Sex = 'Male'
GROUP BY cs.Cancer_Site
ORDER BY Male_Cases DESC;

-- 9. أكثر أنواع السرطان انتشارًا بين الإناث
SELECT TOP 5 
    cs.Cancer_Site,
    COUNT(f.Diagnosis_Key) AS Female_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Patient p ON f.Patient_Key = p.Patient_Key
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
WHERE p.Sex = 'Female'
GROUP BY cs.Cancer_Site
ORDER BY Female_Cases DESC;

-- 10. توزيع حالات السرطان حسب الحالة الاجتماعية
SELECT 
    d.Marital_Status,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Demographics d ON f.Demographics_Key = d.Demographics_Key
GROUP BY d.Marital_Status
ORDER BY Total_Cases DESC;

-- 11. توزيع الحالات حسب نوع المنطقة
SELECT 
    d.Area_Type,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Demographics d ON f.Demographics_Key = d.Demographics_Key
GROUP BY d.Area_Type;

-- 12. أكثر نوع سرطان شيوعاً لكل فئة عمرية
WITH RankedCancer AS (
    SELECT 
        d.Age_Group,
        cs.Cancer_Site,
        COUNT(f.Diagnosis_Key) AS Total_Cases,
        ROW_NUMBER() OVER(PARTITION BY d.Age_Group ORDER BY COUNT(f.Diagnosis_Key) DESC) AS Rank_Num
    FROM dbo.Fact_Tumor_Diagnosis f
    LEFT JOIN dbo.Dim_Demographics d ON f.Demographics_Key = d.Demographics_Key
    LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
    GROUP BY d.Age_Group, cs.Cancer_Site
)
SELECT Age_Group, Cancer_Site, Total_Cases
FROM RankedCancer
WHERE Rank_Num = 1;

-- 13. أكثر 10 مواقع أساسية للسرطان (Primary Site Name)
SELECT TOP 10 
    cs.Primary_Site_Name,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY cs.Primary_Site_Name
ORDER BY Total_Cases DESC;

-- 14. أكثر Primary Site بيحصل منه انتشار لمكان تاني
SELECT TOP 5 
    cs.Primary_Site_Name,
    COUNT(f.Diagnosis_Key) AS Metastatic_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
LEFT JOIN dbo.Dim_Metastasis m ON f.Metastasis_Key = m.Metastasis_Key
WHERE m.Mets_Bone = 'Yes' OR m.Mets_Brain = 'Yes' OR m.Mets_Liver = 'Yes' OR m.Mets_Lung = 'Yes' OR m.Mets_Other = 'Yes'
GROUP BY cs.Primary_Site_Name
ORDER BY Metastatic_Cases DESC;

-- 15. توزيع الحالات حسب مرحلة السرطان (Stage)
SELECT 
    sg.Stage,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY sg.Stage
ORDER BY Total_Cases DESC;

-- 16. عدد الحالات في كل مجموعة مراحل eod_stage_group
SELECT 
    sg.EOD_Stage_Group,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY sg.EOD_Stage_Group
ORDER BY Total_Cases DESC;

-- 17. متوسط حجم الورم وتحديد أعلى الأنواع في متوسط الحجم
SELECT 
    cs.Cancer_Site,
    AVG(CAST(f.Tumor_Size_MM AS FLOAT)) AS Avg_Tumor_Size_MM,
    COUNT(f.Diagnosis_Key) AS Sample_Size
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
WHERE f.Tumor_Size_MM IS NOT NULL AND f.Tumor_Size_MM < 990 -- استبعاد القيم الخاصة بالـ Unknown
GROUP BY cs.Cancer_Site
ORDER BY Avg_Tumor_Size_MM DESC;

-- 18. متوسط عدد العقد الليمفاوية المفحوصة (Nodes Examined)
SELECT 
    AVG(Nodes_Examined) AS Avg_Nodes_Examined
FROM dbo.Fact_Tumor_Diagnosis
WHERE Nodes_Examined >= 0 
    AND Nodes_Examined < 90;

-- 19. متوسط العقد الليمفاوية الإيجابية لكل نوع سرطان
SELECT 
    cs.Cancer_Site,
    AVG(f.Nodes_Positive) AS Avg_Nodes_Positive
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
WHERE f.Nodes_Positive >= 0 
    AND f.Nodes_Positive < 90
GROUP BY cs.Cancer_Site
ORDER BY Avg_Nodes_Positive DESC;

-- 20. عدد الحالات المسجل فيها انتشار لكل نوع
SELECT 
    cs.Cancer_Site,
    COUNT(CASE WHEN m.Mets_Bone = 'Yes' OR m.Mets_Brain = 'Yes' OR m.Mets_Liver = 'Yes' OR m.Mets_Lung = 'Yes' THEN 1 END) AS Has_Metastasis_Count
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
LEFT JOIN dbo.Dim_Metastasis m ON f.Metastasis_Key = m.Metastasis_Key
GROUP BY cs.Cancer_Site
ORDER BY Has_Metastasis_Count DESC;

-- 21. نسبة الحالات حسب الانتشار الـ EOD_M
SELECT 
    sg.EOD_M,
    COUNT(f.Diagnosis_Key) AS Total_Cases,
    CAST(COUNT(f.Diagnosis_Key) * 100.0 / SUM(COUNT(f.Diagnosis_Key)) OVER() AS DECIMAL(5,2)) AS Percentage
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY sg.EOD_M;

-- 22. توزيع الحالات حسب درجة الورم Summary_Grade
SELECT 
    sg.Summary_Grade,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY sg.Summary_Grade;

-- 23. أكثر أنواع السرطان ظهوراً في مراحل متقدمة (Stage IV)
SELECT TOP 5 
    cs.Cancer_Site,
    COUNT(f.Diagnosis_Key) AS Advanced_Stage_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
WHERE sg.Stage LIKE '%IV%' OR sg.EOD_Stage_Group LIKE '%4%'
GROUP BY cs.Cancer_Site
ORDER BY Advanced_Stage_Cases DESC;

-- 24. عدد الحالات المسجل لها إجراء جراحي
SELECT 
    t.Surgery_Status,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Treatment t ON f.Treatment_Key = t.Treatment_Key
GROUP BY t.Surgery_Status;

-- 25. أكثر أنواع السرطان اللس بتظهر معها حالات علاج كيميائي
SELECT TOP 5 
    cs.Cancer_Site,
    COUNT(f.Diagnosis_Key) AS Chemo_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
LEFT JOIN dbo.Dim_Treatment t ON f.Treatment_Key = t.Treatment_Key
WHERE t.Chemotherapy LIKE '%Yes%' OR t.Chemotherapy NOT IN ('No/Unknown', 'Unknown')
GROUP BY cs.Cancer_Site
ORDER BY Chemo_Cases DESC;

-- 26. توزيع العلاج الإشعاعي حسب نوع السرطان
SELECT 
    cs.Cancer_Site,
    t.Radiation,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
LEFT JOIN dbo.Dim_Treatment t ON f.Treatment_Key = t.Treatment_Key
GROUP BY cs.Cancer_Site, t.Radiation;

-- 27. توزيع الحالات حسب طريقة التشخيص
SELECT 
    r.Diagnosis_Method,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Record_Info r ON f.Record_Info_Key = r.Record_Info_Key
GROUP BY r.Diagnosis_Method
ORDER BY Total_Cases DESC;

-- 28. متوسط عدد الأيام بين التشخيص والعلاج Days_To_Treatment
SELECT 
    AVG(Days_To_Treatment) AS Avg_Days_To_Treatment
FROM dbo.Fact_Tumor_Diagnosis

-- 29. أنواع السرطان التي لديها أطول متوسط مدة حتى العلاج
SELECT TOP 5 
    cs.Cancer_Site,
    AVG(f.Days_To_Treatment) AS Avg_Days_To_Treatment
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY cs.Cancer_Site
ORDER BY Avg_Days_To_Treatment DESC;

-- 30. متوسط مدة الوصول للعلاج حسب مرحلة السرطان
SELECT 
    sg.Stage,
    AVG(f.Days_To_Treatment) AS Avg_Days_To_Treatment
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY sg.Stage
ORDER BY Avg_Days_To_Treatment DESC;

-- 31. توزيع حالات سرطان الثدي حسب ER, PR, HER2
SELECT 
    b.ER_Status,
    b.PR_Status,
    b.HER2_Status,
    b.Breast_Subtype,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Biomarkers b ON f.Biomarker_Key = b.Biomarker_Key
GROUP BY b.ER_Status, b.PR_Status, b.HER2_Status, b.Breast_Subtype;

-- 32. اختلافات طرق العلاج بين الفئات العمرية
SELECT 
    d.Age_Group,
    t.Chemotherapy,
    t.Radiation,
    t.Surgery_Status,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Demographics d ON f.Demographics_Key = d.Demographics_Key
LEFT JOIN dbo.Dim_Treatment t ON f.Treatment_Key = t.Treatment_Key
GROUP BY d.Age_Group, t.Chemotherapy, t.Radiation, t.Surgery_Status;

-- 33. عدد السجلات المسجل فيها المريض متوفى Vital_Status
SELECT 
    o.Vital_Status,
    COUNT(f.Diagnosis_Key) AS Total_Records
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Outcome o ON f.Outcome_Key = o.Outcome_Key
GROUP BY o.Vital_Status;

-- 34. توزيع أسباب الوفاة Cause_Of_Death
SELECT TOP 10 
    o.Cause_Of_Death,
    COUNT(f.Diagnosis_Key) AS Total_Deaths
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Outcome o ON f.Outcome_Key = o.Outcome_Key
WHERE o.Vital_Status LIKE '%Dead%'
GROUP BY o.Cause_Of_Death
ORDER BY Total_Deaths DESC;

-- 35. عدد الوفيات المرتبطة بالسرطان مقارنة بالأسباب الأخرى
SELECT 
    CASE 
        -- حددنا الأسباب غير السرطانية (الغير مرتبطة بالأورام) صراحة:
        WHEN o.Cause_Of_Death IN (
            'Diseases of Heart', 
            'Cerebrovascular Diseases', 
            'Alzheimers (CD-9 and 10 only)', 
            'Accidents and Adverse Effects', 
            'Diabetes Mellitus',
            'Chronic Liver Disease and Cirrhosis',
            'Chronic Obstructive Pulmonary Disease and Allied...',
            'Nephritis, Nephrotic Syndrome and Nephrosis',
            'Pneumonia and Influenza',
            'Septicemia',
            'Suicide and Self-Inflicted Injury',
            'Homicide and Legal Intervention',
            'Other Cause of Death',
            'Symptoms, Signs and Ill-Defined Conditions'
        ) OR o.Cause_Of_Death LIKE '%Other%' 
          OR o.Cause_Of_Death LIKE '%Disease%' 
          OR o.Cause_Of_Death LIKE '%Accident%' THEN 'Other Cause of Death'
        
        -- أي حاجة تانية (أسماء الأعضاء وأسماء الأورام) هتعتبر وفاة بسبب السرطان
        ELSE 'Cancer Specific Death'
    END AS Death_Category,
    COUNT(f.Diagnosis_Key) AS Total_Cases
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Outcome o ON f.Outcome_Key = o.Outcome_Key
WHERE o.Vital_Status LIKE '%Dead%'
GROUP BY 
    CASE 
        WHEN o.Cause_Of_Death IN (
            'Diseases of Heart', 
            'Cerebrovascular Diseases', 
            'Alzheimers (CD-9 and 10 only)', 
            'Accidents and Adverse Effects', 
            'Diabetes Mellitus',
            'Chronic Liver Disease and Cirrhosis',
            'Chronic Obstructive Pulmonary Disease and Allied...',
            'Nephritis, Nephrotic Syndrome and Nephrosis',
            'Pneumonia and Influenza',
            'Septicemia',
            'Suicide and Self-Inflicted Injury',
            'Homicide and Legal Intervention',
            'Other Cause of Death',
            'Symptoms, Signs and Ill-Defined Conditions'
        ) OR o.Cause_Of_Death LIKE '%Other%' 
          OR o.Cause_Of_Death LIKE '%Disease%' 
          OR o.Cause_Of_Death LIKE '%Accident%' THEN 'Other Cause of Death'
        ELSE 'Cancer Specific Death'
    END
ORDER BY Total_Cases DESC;

-- 36. متوسط Survival_Months حسب نوع السرطان
SELECT 
    cs.Cancer_Site,
    AVG(f.Survival_Months) AS Avg_Survival_Months
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY cs.Cancer_Site
ORDER BY Avg_Survival_Months DESC;

-- 37. متوسط مدة البقاء المسجلة حسب مرحلة السرطان
SELECT 
    sg.Stage,
    AVG(f.Survival_Months) AS Avg_Survival_Months
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY sg.Stage
ORDER BY Avg_Survival_Months DESC;

-- 38. اختلاف مدة البقاء بين الفئات العمرية
SELECT 
    d.Age_Group,
    AVG(f.Survival_Months) AS Avg_Survival_Months
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Demographics d ON f.Demographics_Key = d.Demographics_Key
GROUP BY d.Age_Group
ORDER BY Avg_Survival_Months ASC;

-- 39. أنواع السرطان التي لديها أقل متوسط مدة بقاء
SELECT TOP 5 
    cs.Cancer_Site,
    AVG(f.Survival_Months) AS Avg_Survival_Months
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY cs.Cancer_Site
ORDER BY Avg_Survival_Months ASC;

-- 40. نسبة السجلات المسجل فيها انتشار بعيد بين الحالات المتوفاة
SELECT 
    CAST(COUNT(CASE WHEN m.Mets_Bone = 'Yes' OR m.Mets_Brain = 'Yes' OR m.Mets_Liver = 'Yes' OR m.Mets_Lung = 'Yes' THEN 1 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Deceased_With_Metastasis_Percentage
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Outcome o ON f.Outcome_Key = o.Outcome_Key
LEFT JOIN dbo.Dim_Metastasis m ON f.Metastasis_Key = m.Metastasis_Key
WHERE o.Vital_Status LIKE '%Dead%';

-- 41. الاختلاف في مدة البقاء للمراحل المختلفة
SELECT 
    sg.EOD_Stage_Group,
    MIN(f.Survival_Months) AS Min_Months,
    AVG(f.Survival_Months) AS Avg_Months,
    MAX(f.Survival_Months) AS Max_Months
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY sg.EOD_Stage_Group;

-- 42. ترتيب أنواع السرطان حسب عدد الحالات داخل كل فئة عمرية باستخدام DENSE_RANK()
SELECT 
    d.Age_Group,
    cs.Cancer_Site,
    COUNT(f.Diagnosis_Key) AS Total_Cases,
    DENSE_RANK() OVER(PARTITION BY d.Age_Group ORDER BY COUNT(f.Diagnosis_Key) DESC) AS Cancer_Rank
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Demographics d ON f.Demographics_Key = d.Demographics_Key
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY d.Age_Group, cs.Cancer_Site;

-- 43. نسبة كل نوع سرطان من إجمالي الحالات المسجلة في كل سنة
SELECT 
    f.Diagnosis_Year,
    cs.Cancer_Site,
    COUNT(f.Diagnosis_Key) AS Site_Cases,
    CAST(COUNT(f.Diagnosis_Key) * 100.0 / SUM(COUNT(f.Diagnosis_Key)) OVER(PARTITION BY f.Diagnosis_Year) AS DECIMAL(5,2)) AS Yearly_Percentage
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY f.Diagnosis_Year, cs.Cancer_Site
ORDER BY f.Diagnosis_Year, Site_Cases DESC;

-- 44. احسب التغير السنوي في عدد الحالات المسجلة لكل نوع سرطان و حدد أنواع السرطان التي زاد عدد الحالات المسجلة لها مقارنة بالسنة السابقة
WITH YearlyTrends AS (
    SELECT 
        f.Diagnosis_Year,
        cs.Cancer_Site,
        COUNT(f.Diagnosis_Key) AS Current_Year_Cases,
        LAG(COUNT(f.Diagnosis_Key)) OVER(PARTITION BY cs.Cancer_Site ORDER BY f.Diagnosis_Year) AS Prev_Year_Cases
    FROM dbo.Fact_Tumor_Diagnosis f
    LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
    GROUP BY f.Diagnosis_Year, cs.Cancer_Site
)
SELECT 
    Diagnosis_Year,
    Cancer_Site,
    Current_Year_Cases,
    Prev_Year_Cases,
    (Current_Year_Cases - Prev_Year_Cases) AS Yearly_Change,
    CASE WHEN Current_Year_Cases > Prev_Year_Cases THEN 'Increased' ELSE 'Decreased/Equal' END AS Growth_Status
FROM YearlyTrends
WHERE Prev_Year_Cases IS NOT NULL;

-- 45. أنواع السرطان التي يتجاوز متوسط مدة الوصول للعلاج فيها المتوسط العام للداتا
WITH OverallAvg AS (
    SELECT AVG(Days_To_Treatment) AS Global_Avg
    FROM dbo.Fact_Tumor_Diagnosis
)
SELECT 
    cs.Cancer_Site,
    AVG(f.Days_To_Treatment) AS Site_Avg_Days
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
CROSS JOIN OverallAvg o
GROUP BY cs.Cancer_Site, o.Global_Avg
HAVING AVG(f.Days_To_Treatment) > o.Global_Avg;

-- 46. أكثر 5 أنواع سرطان من حيث متوسط حجم الورم بشرط عدد السجلات لا يقل عن 50 سجل
SELECT TOP 5 
    cs.Cancer_Site,
    AVG(f.Tumor_Size_MM) AS Avg_Tumor_Size,
    COUNT(f.Diagnosis_Key) AS Valid_Record_Count
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Cancer_Site cs ON f.Cancer_Site_Key = cs.Cancer_Site_Key
GROUP BY cs.Cancer_Site
HAVING COUNT(f.Diagnosis_Key) >= 50
ORDER BY Avg_Tumor_Size DESC;

-- 47. مقارنة توزيع مراحل السرطان بين الذكور والإناث
SELECT 
    p.Sex,
    sg.Stage,
    COUNT(f.Diagnosis_Key) AS Total_Cases,
    CAST(COUNT(f.Diagnosis_Key) * 100.0 / SUM(COUNT(f.Diagnosis_Key)) OVER(PARTITION BY p.Sex) AS DECIMAL(5,2)) AS Percentage_Within_Sex
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Patient p ON f.Patient_Key = p.Patient_Key
LEFT JOIN dbo.Dim_Staging_Grade sg ON f.Staging_Grade_Key = sg.Staging_Grade_Key
GROUP BY p.Sex, sg.Stage
ORDER BY p.Sex, Total_Cases DESC;

-- 48. فحص المرضى الذين لديهم أكثر من سجل لمعرفة هل هي أورام متعددة أم تكرارات
SELECT 
    p.Patient_ID,
    COUNT(f.Diagnosis_Key) AS Total_Records,
    COUNT(DISTINCT f.Cancer_Site_Key) AS Distinct_Sites_Count,
    CASE 
        WHEN COUNT(DISTINCT f.Cancer_Site_Key) > 1 THEN 'Multiple Primary Tumors'
        ELSE 'Possible Data Duplication or Recurrence'
    END AS Patient_Diagnosis_Type
FROM dbo.Fact_Tumor_Diagnosis f
LEFT JOIN dbo.Dim_Patient p ON f.Patient_Key = p.Patient_Key
GROUP BY p.Patient_ID
HAVING COUNT(f.Diagnosis_Key) > 1;