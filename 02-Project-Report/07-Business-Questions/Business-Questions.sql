-- 1. Among resolved loans, what share were fully paid and what share were charged off, and how many loans are still unresolved?

select 
	round(
		count(*) 
		filter (where loan_status = 'Fully Paid') * 100.0 
		/ count(*) 
		filter(where loan_status in ('Fully Paid', 'Charged Off'))
	,2) as fully_paid_share,
	round(
		count(*) filter (where loan_status = 'Charged Off') * 100.0 
		/ count(*)filter(where loan_status in ('Fully Paid', 'Charged Off'))
		,2) as charged_off_share,
	count(loan_status) 
	filter (where loan_status not in ('Fully Paid', 'Charged Off')) as total_unresolved_loans
from credit_default_risk;


-- 2. How does the default rate vary across grades A to G, and does it rise steadily?

select 
	grade,
	count(loan_status) filter(where loan_status in ('Fully Paid', 'Charged Off')) as resolved_loans,
	round(
		100.0 * count(*) 
		/ sum(count(*)) over() 
	,2) as share_of_resolevd_loans,
	count(loan_status) filter (where loan_status = 'Charged Off') as charged_off_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
		filter(where loan_status in ('Fully Paid', 'Charged Off'))
	,2) as default_rate,
	round(
		count(*) filter (where loan_status = 'Charged Off') * 100.0 
		/ sum(count(*)filter (where loan_status = 'Charged Off')) over()
	,2) as share_of_charge_off
from credit_default_risk
group by 1
order by 1;


-- 3.How do average interest rates and default rates vary across loan grades?

select 
	grade,
	count(*) as resolved_loans,
	round(
		100.0 * count(*) 
		/ sum(count(*)) over() 
	,2) as share_of_resolevd_loans, 
	round(
		avg(int_rate)::numeric
	,2)	as avg_int_rate,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk
where loan_status in ('Fully Paid', 'Charged Off')
group by 1
order by 1;


-- 4. How has the default rate changed by issue year among loans old enough to have completed their term?


select 
	extract (year from issue_d)::int as issue_year,
	term,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
		filter(where loan_status in ('Fully Paid', 'Charged Off'))
	,2) as default_rate,
	count(*) filter (where loan_status in ('Fully Paid', 'Charged Off')) as resolved_loans
from credit_default_risk
where 
	extract (year from issue_d) in (2007, 2008, 2009, 2010, 2011, 2012, 2013, 2014, 2015) and term = '36 months'
	or extract (year from issue_d) in (2007, 2008, 2009, 2010, 2011, 2012, 2013) and term = '60 months'
group by 1,2
order by 1;


-- 5. How does the default rate vary across annual income bands?
select
	case
		when annual_inc is null or annual_inc = 0 then '0. Not reported'
		when annual_inc < 20000 then '1. Under 20k'
		when annual_inc < 40000 then '2. 20k - 40k'
		when annual_inc < 60000 then '3. 40k - 60k'
		when annual_inc < 80000 then '4. 60k - 80k'
		when annual_inc < 100000 then '5. 80k - 100k'
		when annual_inc < 150000 then '6. 100k - 150k'
		when annual_inc < 200000 then '7. 150k - 200k'
		else '8. 200k+'
	end income_band,
	count(*) as resolved_loans,
	round(
		100.0 * count(*) / 
		sum(count(*)) over()
		,2) as share_of_resolved_loans,
	count(*) filter(where loan_status = 'Charged Off') as charged_off_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;


-- 6. How does the default rate vary across debt-to-income(dti) bands?
select
	case
		when dti is null or dti = 999  or dti < 0 then 'A. Not Reported/ Negative Value/ Is 999'
		when dti = 0 then 'B. Is 0'
		when dti <= 10 then 'C. 1 - 10'
		when dti <= 20 then 'D. 11 - 20'
		when dti <= 30 then 'E. 21 - 30'
		when dti <= 40 then 'F. 31 - 40'
		when dti <= 998 then 'G. 41 - 998'
	end dti_band,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	count(*) filter(where loan_status = 'Charged Off') as charged_off_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;


-- 7. How does the default rate vary across revolving utilization bands?
select 
	case
		when revol_util is null then 'A. Not Reported'
		when revol_util <= 20 then 'B. 0 - 20' 
		when revol_util <= 40 then 'C. 21 - 40'
		when revol_util <= 60 then 'D. 41 - 60'
		when revol_util <= 80 then 'E. 61 - 80'
		when revol_util <= 100 then 'F. 81 - 100'
		else 'G. 100+'
	end revol_util_band,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	count(*) filter(where loan_status = 'Charged Off') as defaulted_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;


--8A. How does the default rate vary by home ownership status?

select 
	home_ownership,
	round(
		avg(annual_inc)::numeric
		,2) as avg_annual_inc,
		count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
		,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by default_rate desc;

-- 8B. Does the difference in default rate between home ownership groups still hold within each annual income band?
select 
	case
		when annual_inc < 20000 then '1. Under 20k'
		when annual_inc < 40000 then '2. 20k - 40k'
		when annual_inc < 60000 then '3. 40k - 60k'
		when annual_inc < 80000 then '4. 60k - 80k'
		when annual_inc < 100000 then '5. 80k - 100k'
		when annual_inc < 150000 then '6. 100k - 150k'
		else '8. 150k+'
	end income_band,
	home_ownership,
	count(*) as resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where 
	loan_status in ('Charged Off', 'Fully Paid') 
	and annual_inc > 0 
	and home_ownership in ('MORTGAGE', 'OWN', 'RENT')
group by 1,2
order by 1,2;


-- 9. How does the default rate vary with the length of the borrower’s credit history at the time of the loan?
select 
	case 
		When earliest_cr_line is null then '0. Not reported'
		when date_part('year', age(issue_d, earliest_cr_line)) <= 5 then '1.  5 years and less'
		when date_part('year', age(issue_d, earliest_cr_line)) <= 10 then '2. 6 - 10 years'
		when date_part('year', age(issue_d, earliest_cr_line)) <= 15 then '3. 11 - 15 years'
		when date_part('year', age(issue_d, earliest_cr_line)) <= 20 then '4. 16 - 20 years'
		when date_part('year', age(issue_d, earliest_cr_line)) <= 25 then '5. 21 - 25 years'
		when date_part('year', age(issue_d, earliest_cr_line)) <= 30 then '6. 26 - 30 years'
		else '7. Over 30 years' 
	end as credit_history,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;


-- 10. How does the default rate vary with the number of credit inquiries in the last 6 months?

select 
	case 
		when inq_last_6mths is null then '0. Not Reported'
		when inq_last_6mths = 0 then '1. No inquiries'
		when inq_last_6mths = 1 then '2. 1 inquiry'
		when inq_last_6mths = 2 then '3. 2 inquiries'
		when inq_last_6mths <=4 then '4. 3 - 4 inquiries'
		when inq_last_6mths <=6 then '5. 5 - 6 inquiries'
		else '6. 7 or more inquiries'
	end as inq_last_6mths_band,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;


-- 11. How does the default rate vary with the number of delinquencies in the last 2 years?

select 
	case 
		when delinq_2yrs is null then '0. Not Reported'
		when delinq_2yrs = 0 then '1. No delinquencies'
		when delinq_2yrs = 1 then '2. 1 delinquency'
		when delinq_2yrs = 2 then '3. 2 delinquencies'
		else '4. 3 or more delinquencies'
	end as delinq_2yrs_band,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;


-- 12. How does the default rate vary across FICO score bands?

select 
	case 
		when fico_range_low is null then '0. Not reported'
        when fico_range_low < 660 then '1. Under 660'
        when fico_range_low < 680 then '2. 660 - 679'
        when fico_range_low < 700 then '3. 680 - 699'
        when fico_range_low < 720 then '4. 700 - 719'
        when fico_range_low < 740 then '5. 720 - 739'
        when fico_range_low < 760 then '6. 740 - 759'
        when fico_range_low < 780 then '7. 760 - 779'
        when fico_range_low < 800 then '8. 780 - 799'
        else '9. 800 or more'
	end as fico_range,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;


-- 13. How does the default rate vary by loan amount band?

select 
	case 
		when loan_amnt <= 5000 then '1. 5k and Below'
		when loan_amnt <= 10000 then '2. 5001 - 10000'
		when loan_amnt <= 15000 then '3. 10001 - 15000'
		when loan_amnt <= 20000 then '4. 15001 - 20000'
		when loan_amnt <= 25000 then '5. 20001 - 25000'
		when loan_amnt <= 30000 then '6. 25001 - 30000'
		when loan_amnt <= 35000 then '7. 30001 - 35000'
		else '8. 35001 - 40000'
	end as loan_amnt_band,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid') and loan_amnt <= 35000
group by 1
order by 1;


-- 14. How does the default rate differ between 36-month and 60-month loans issued 2007 to 2013?

select
	term,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid') and issue_d >= '2007-06-01' and issue_d <= '2013-12-31'
group by 1
order by 1;


-- 15. How does the default rate vary by loan purpose?

select 
	purpose,
	count(*) as resolved_loans,
	round(
		100.0 * count(*)
		/ sum(count(*)) over() 
	,2) as share_of_resolved_loans,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(*)
	,2) as default_rate
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
having count(*) >= 1000
order by default_rate desc;

	
-- 16. Which states have the highest and lowest default rates, among states with enough resolved loans?

select
	cdr.addr_state,
	count(cdr.*) as resolved_loans,
	round(
		count(cdr.*) 
		filter(where loan_status = 'Charged Off') * 100.0
		/ count(cdr.*)
	,2) as default_rate
from credit_default_risk cdr
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
having count(cdr.*) >= 1000
order by default_rate desc;


-- 17. Does the relationship between default rate and DTI (or FICO) still hold within each grade group, or is it explained by the grade?

--DTI
select
	grade,
	count(*) filter (where dti <= 10) as dti_0_10,
	count(*) filter(where loan_status = 'Charged Off'and dti <= 10) as crg_off_0_10,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off' and dti <= 10) * 100.0
		/ count(*) filter (where dti <= 10)
	,2) as dflt_rt_0_10,
	count(*) filter (where dti > 10 and dti <= 20) as dti_11_20,
	count(*) filter(where loan_status = 'Charged Off' and dti > 10 and dti <= 20) as crg_off_11_20,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off' and dti > 10 and dti <= 20) * 100.0
		/ count(*) filter (where dti > 10 and dti <= 20)
	,2) as dflt_rt_11_20,
	count(*) filter (where dti >20 and dti <= 30) as dti_21_30,
	count(*) filter(where loan_status = 'Charged Off'and dti >20 and dti <= 30) as crg_off_21_30,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off' and dti >20 and dti <= 30) * 100.0
		/ count(*) filter (where dti >20 and dti <= 30)
	,2) as dflt_rt_20_30,
	count(*) filter (where dti >30 and dti <= 998) as dti_31_998,
	count(*) filter(where loan_status = 'Charged Off' and dti >30 and dti <= 998) as crg_off_31_998,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off' and dti >30 and dti <= 998) * 100.0
		/ count(*) filter (where dti >30 and dti <= 998)
	,2) as dflt_rt_31_998
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid') and dti is not null and dti >= 0 and dti < 999
group by 1
order by 1;

--FICO

select grade,
count(*) filter (where fico_range_low < 680) as fico_under_680,
count(*) filter (where fico_range_low < 680 and loan_status = 'Charged Off') as crg_off_680,
round(
		count(*) 
		filter(where loan_status = 'Charged Off' and fico_range_low < 680) * 100.0
		/ count(*) filter (where fico_range_low < 680)
	,2) as dflt_rt_680,
count(*) filter (where fico_range_low >= 680 and fico_range_low < 700) as fico_680_699,
count(*) filter (where fico_range_low >= 680 and fico_range_low < 700 and loan_status = 'Charged Off') as crg_off_680_699,
round(
		count(*) 
		filter(where loan_status = 'Charged Off' and fico_range_low >= 680 and fico_range_low < 700) * 100.0
		/ count(*) filter (where fico_range_low >= 680 and fico_range_low < 700)
	,2) as dflt_rt_680_699,	
count(*) filter (where fico_range_low >= 700 and fico_range_low < 720) as fico_700_719,
count(*) filter (where fico_range_low >= 700 and fico_range_low < 720 and loan_status = 'Charged Off') as crg_off_700_719,
round(
		count(*) 
		filter(where loan_status = 'Charged Off' and fico_range_low >= 700 and fico_range_low < 720) * 100.0
		/ count(*) filter (where fico_range_low >= 700 and fico_range_low < 720)
	,2) as dflt_rt_700_719,		
count(*) filter (where fico_range_low >= 720) as fico_over_719,
count(*) filter (where fico_range_low >= 720 and loan_status = 'Charged Off') as crg_off_over_719,
round(
		count(*) 
		filter(where loan_status = 'Charged Off' and fico_range_low >= 720) * 100.0
		/ count(*) filter (where fico_range_low >= 720)
	,2) as dflt_rt_719
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid')
group by 1
order by 1;

	


-- 18. Which combinations of grade and term (loans issued 2007 to 2013) have the highest default rates?

select 
	grade,
	count(*) filter (where term = '36 months') as loans_36m,
	count(*) filter (where term = '36 months' and loan_status = 'Charged Off') as charged_off_36m,
	round(
		count(*) 
		filter(where loan_status = 'Charged Off' and term = '36 months') * 100.0
		/ count(*) filter (where term = '36 months')
	,2) as default_rate_36m,
	count(*) filter (where term = '60 months') as loans_60m,
	count(*) filter (where term = '60 months' and loan_status = 'Charged Off') as charged_off_60m,
		round(
		count(*) 
		filter(where loan_status = 'Charged Off' and term = '60 months') * 100.0
		/ count(*)  filter (where term = '60 months')
	,2) as default_rate_60m
from credit_default_risk cdr 
where loan_status in ('Charged Off', 'Fully Paid') and issue_d >= '2007-06-01' and issue_d <= '2013-12-31'
group by grade;

















































