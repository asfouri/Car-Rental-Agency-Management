<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Accès refusé"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<section class="card"><h1>Accès refusé</h1><p>Votre compte ne permet pas d’accéder à cette page.</p><a href="${base}/home" class="secondary">Retour à l’accueil</a></section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
