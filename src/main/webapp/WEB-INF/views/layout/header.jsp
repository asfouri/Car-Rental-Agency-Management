<%@ page pageEncoding="UTF-8" %>
<c:set var="base" value="${pageContext.request.contextPath}"/>
<c:set var="account" value="${sessionScope.account}"/>
<c:set var="labels" value="${{'AVAILABLE':'Disponible','RENTED':'Loué','MAINTENANCE':'Maintenance','CONFIRMED':'Confirmée','CANCELLED':'Annulée','PICKED_UP':'En cours','COMPLETED':'Terminée','ACTIVE':'En cours','RETURNED':'Terminée','PETROL':'Essence','DIESEL':'Diesel','HYBRID':'Hybride','ELECTRIC':'Électrique','OTHER':'Autre','MANUAL':'Manuelle','AUTOMATIC':'Automatique','ADMIN':'Administrateur','AGENT':'Agent','CUSTOMER':'Client'}}"/>
<fmt:setLocale value="fr_MA"/>
<!doctype html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title><c:out value="${pageTitle}"/> · AutoLoc</title>
    <link rel="stylesheet" href="${base}/css/style.css?v=8">
    <script defer src="${base}/js/app.js?v=2"></script>
</head>
<body>
<a class="skip" href="#main">Aller au contenu</a>
<header class="site-header">
    <div class="shell navigation">
        <a href="${base}/home" class="brand"><span class="brand-mark" aria-hidden="true">A</span><span>AutoLoc</span></a>
        <nav aria-label="Navigation principale">
            <c:choose>
                <c:when test="${account.admin}">
                    <a href="${base}/admin-dashboard">Dashboard</a> <a href="${base}/admin-users">Utilisateurs</a>
                    <a href="${base}/admin-categories">Catégories</a> <a href="${base}/admin-settings">Paramètres</a> <a href="${base}/admin-ml">ML</a>
                    <a href="${base}/agent-fleet">Flotte</a> <a href="${base}/agent-reservations">Réservations</a> <a href="${base}/agent-rentals">Locations</a>
                </c:when>
                <c:when test="${account.agent}">
                    <a href="${base}/agent-dashboard">Tableau de bord</a> <a href="${base}/agent-fleet">Flotte</a> <a href="${base}/agent-reservations">Réservations</a> <a href="${base}/agent-rentals">Locations</a>
                </c:when>
                <c:otherwise>
                    <a href="${base}/home">Accueil</a> <a href="${base}/catalogue">Véhicules</a>
                    <c:if test="${account.customer}"><a href="${base}/client-reservations">Mes réservations</a> <a href="${base}/client-invoices">Mes factures</a></c:if>
                </c:otherwise>
            </c:choose>
        </nav>
        <div class="account">
            <c:choose><c:when test="${empty account}"><a href="${base}/login">Connexion</a> <a href="${base}/register" class="primary">Inscription</a></c:when><c:otherwise><span class="account-name"><c:out value="${account.fullName}"/></span><form class="" action="${base}/logout" method="post"><input type="hidden" name="_csrf" value="${csrf}"><button class="secondary" type="submit">Déconnexion</button></form></c:otherwise></c:choose>
        </div>
    </div>
</header>
<main class="shell" id="main">
    <c:if test="${not empty notice}"><p class="message success" role="status"><c:out value="${notice}"/></p></c:if>
    <c:if test="${not empty error}"><p class="message error" role="alert"><c:out value="${error}"/></p></c:if>
