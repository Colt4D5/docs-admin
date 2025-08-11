</main>

<div id="toast-container"></div>

<footer id="footer" className="container">
    <p class="text-center"><sup>©</sup> <span id="footer-year">2025</span> | <span id="gavin-smellson-easter-egg">All rights reserved<sup>®</sup> <!-- <img src="/register/<%=AppRoot%>/assets/images/gavin_smellson.gif" alt="Gavin Smellson" /> --></span></p>
</footer>

<script src="/register/<%=AppRoot%>/assets/js/jquery-3.6.0.min.js"></script>
<script type="text/javascript" src="/register/<%=AppRoot%>/assets/js/bootstrap.min.js"></script>
<script type="text/javascript" src="/register/<%=AppRoot%>/assets/js/jquery.bootstrap.min.js"></script>

<script type="text/javascript" src="/register/<%=AppRoot%>/assets/js/toast.js"></script>

<script>
    $(document).ready(function() {
        $('#footer-year').text(new Date().getFullYear());
    });
</script>

<script type="text/javascript" src="/register/<%=AppRoot%>/assets/js/dataTables.min.js"></script>