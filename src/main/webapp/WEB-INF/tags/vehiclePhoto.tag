<%@ tag pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ attribute name="vehicle" required="true" type="ma.uir.awd.model.Vehicle" %>
<%@ attribute name="thumbnail" required="false" type="java.lang.Boolean" %>
<c:set var="imageClass" value="${thumbnail ? 'table-photo' : 'vehicle-image'}"/>
<c:choose>
    <c:when test="${not empty vehicle.photoUrl}">
        <c:url var="photoUrl" value="/photo">
            <c:param name="id" value="${vehicle.id}"/>
        </c:url>
        <img class="${imageClass}" src="${photoUrl}" alt="<c:out value="${vehicle.name}"/>" loading="lazy">
    </c:when>
    <c:otherwise>
        <%-- The coordinates follow the four-by-four sheet in images/vehicle-demo-grid.*. --%>
        <c:set var="positions" value="${{
            'Dacia Duster':'0% 0%', 'Dacia Logan':'33.333% 0%', 'Dacia Sandero':'66.667% 0%', 'Fiat Tipo':'100% 0%',
            'Hyundai Tucson':'0% 33.333%', 'Peugeot 208':'33.333% 33.333%', 'Peugeot 3008':'66.667% 33.333%', 'Peugeot 308':'100% 33.333%',
            'Peugeot Rifter':'0% 66.667%', 'Renault Clio':'33.333% 66.667%', 'Renault Trafic':'66.667% 66.667%', 'Skoda Octavia':'100% 66.667%',
            'Toyota Yaris':'0% 100%', 'Volkswagen Golf':'33.333% 100%'
        }}"/>
        <c:set var="position" value="${positions[vehicle.name]}"/>
        <c:choose>
            <c:when test="${not empty position}">
                <div class="${imageClass} vehicle-demo-photo" role="img"
                     aria-label="Photo illustrative · <c:out value="${vehicle.name}"/>"
                     title="Photo illustrative">
                    <span style="background-position: ${position}"></span>
                </div>
            </c:when>
            <c:otherwise>
                <div class="${imageClass} vehicle-placeholder" aria-label="Photo indisponible">
                    <c:if test="${not thumbnail}"><span>Photo du véhicule</span></c:if>
                </div>
            </c:otherwise>
        </c:choose>
    </c:otherwise>
</c:choose>
