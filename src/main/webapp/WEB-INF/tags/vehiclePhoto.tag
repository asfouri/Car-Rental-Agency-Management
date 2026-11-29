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
        <%-- The coordinates follow the luxury vehicle photo sheet. --%>
        <c:set var="positions" value="${{
            'Mercedes-Benz S-Class':'0% 0%', 'BMW 7 Series':'33.333% 0%', 'Audi A8':'66.667% 0%', 'Porsche Panamera':'100% 0%',
            'Mercedes-Benz E-Class':'0% 33.333%', 'BMW 5 Series':'33.333% 33.333%', 'Audi A6':'66.667% 33.333%', 'Tesla Model S':'100% 33.333%',
            'Porsche 911':'0% 66.667%', 'Maserati GranTurismo':'33.333% 66.667%', 'Jaguar F-Type':'66.667% 66.667%', 'Land Rover Range Rover Sport':'100% 66.667%',
            'Porsche Cayenne':'0% 100%', 'Mercedes-Benz GLE':'33.333% 100%', 'Mercedes-Benz V-Class':'66.667% 100%', 'Land Rover Defender 110':'100% 100%'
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
