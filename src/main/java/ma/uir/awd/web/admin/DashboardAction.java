package ma.uir.awd.web.admin;

import ma.uir.awd.metier.IStatsMetier;
import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.math.BigDecimal;
import java.time.Year;
import java.util.Collection;

public class DashboardAction extends BaseAction {
    private Integer year;
    private IStatsMetier.Report report;
    private BigDecimal monthMax;
    private BigDecimal categoryMax;

    @StrutsParameter
    public void setYear(Integer year) { this.year = year; }

    public IStatsMetier.Report getReport() { return report; }

    public BigDecimal getMonthMax() { return monthMax; }

    public BigDecimal getCategoryMax() { return categoryMax; }

    @Override
    protected String run() {
        report = Services.STATS.report(actor(), year == null ? Year.now().getValue() : year);
        monthMax = max(report.months().values());
        categoryMax = max(report.categories().values());
        return SUCCESS;
    }

    private BigDecimal max(Collection<BigDecimal> values) {
        return values.stream().max(BigDecimal::compareTo).orElse(BigDecimal.ZERO).max(BigDecimal.ONE);
    }
}
