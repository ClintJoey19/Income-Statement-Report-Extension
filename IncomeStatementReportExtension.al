reportextension 50105 CustomerListExt extends "Income Statement"
{
    dataset
    {
        add("G/L Account")
        {
            column(DateFilter;"Date Filter")
            {}
        }
    }

    local procedure CalcPeriodAmount(PeriodNo: Integer): Decimal
    var
        Periods: array[12] of Record "Accounting Period";
        GLAcc: Record "G/L Account";
        GLEntry: Record "G/L Entry";
        StartDate: Date;
        EndDate: Date;
        FiscalYearStart: Date;
        FiscalYearEnd: Date;
        PeriodCount: Integer;
        AP: Record "Accounting Period";
        Amount: Decimal;
        PeriodStart: Date;
        PeriodEnd: Date;
    begin
        // read user date filter on the report
        StartDate := "G/L Account".GetRangeMin("Date Filter");
        EndDate := "G/L Account".GetRangeMax("Date Filter");

        if (StartDate = 0D) or (EndDate = 0D) then
            exit(0);

        // get the fiscal year for StartDate
        AP.Reset();
        AP.SetRange("Starting Date", 0D, StartDate);
        if not AP.FindLast() then
            exit(0);

        FiscalYearStart := AP."Starting Date";
        FiscalYearEnd := AP.GetFiscalYearEndDate(StartDate);

        // load all periods of the fiscal year
        AP.Reset();
        AP.SetRange("Starting Date", FiscalYearStart, FiscalYearEnd);
        PeriodCount := 0;

        if AP.FindSet() then begin
            repeat
                PeriodCount += 1;
                if PeriodCount <= 12 then
                    Periods[PeriodCount] := AP;
            until (AP.Next() = 0) or (PeriodCount = 12);
        end;

        // if requested period doesn't exist, return 0
        if (PeriodNo > PeriodCount) or (PeriodNo < 1) then
            exit(0);

        // get period start/end
        PeriodStart := Periods[PeriodNo]."Starting Date";
        PeriodEnd := Periods[PeriodNo]."Ending Date";

        // modify according to user date filter
        if PeriodStart < StartDate then
            PeriodStart := StartDate;
        if PeriodEnd > EndDate then
            PeriodEnd := EndDate;

        // sum G/L entries
        GLEntry.SetRange("G/L Account No.", "G/L Account"."No.");
        GLEntry.SetRange("Posting Date", PeriodStart, PeriodEnd);

        if GLEntry.FindSet() then begin
            GLEntry.CalcSums(Amount);
            exit(Amount);
        end;

        exit(0);
    end;
}