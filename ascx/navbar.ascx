<%
    If Session("superAdmin") = "yes" AndAlso Request.QueryString("switchRole") IsNot Nothing Then
        Dim newRole As String = Request.QueryString("switchRole").ToString()
        Session("pemerRole") = newRole
        Response.Redirect(Request.Url.AbsolutePath)
    End If
%>

<nav class="navbar navbar-static-top">
    <div class="container-fluid">
        <!-- Navbar Header -->
        <div class="navbar-header">
            <a href="/utama.aspx" class="navbar-brand"><b>Lintar</b></a>
            <a href="" class="navbar-brand"> | </a>
            <a href="/dashboard_pemeringkatan/index.aspx" class="navbar-brand"><b>DASHBOARD PEMERINGKATAN</b></a>
            <button type="button" class="navbar-toggle collapsed" data-toggle="collapse" data-target="#navbar-collapse">
                <i class="fa fa-bars"></i>
            </button>
        </div>

        <!-- Navbar Collapse -->
        <div class="collapse navbar-collapse" id="navbar-collapse">
            <!-- Menu Data -->
            <ul class="nav navbar-nav">
                <% If Session("pemerRole") = "admin" Or Session("pemerRole") = "superadmin" Then %>
                <li class="dropdown" style="display:none;">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown">
                        Menu Data <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu" role="menu">
                        <!-- Template QS -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Template QS</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/template/template_qs.aspx">Template QS</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Pembelajaran -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Pembelajaran</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_pembelajaran/exchange_inbound.aspx">Exchange Inbound</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_pembelajaran/exchange_outbound.aspx">Exchange Outbound</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_pembelajaran/dosen_tetap.aspx">Dosen Tetap</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_pembelajaran/mahasiswa.aspx">Mahasiswa</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_pembelajaran/dosen_tamu.aspx">Dosen Tamu</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Bidang Penelitian dan PKM -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Bidang Penelitian dan PKM</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_bidang_penelitian_dan_pkm/penelitian_dosen.aspx">Penelitian Dosen</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_bidang_penelitian_dan_pkm/luaran_penelitian.aspx">Luaran Penelitian</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_bidang_penelitian_dan_pkm/penelitian_luar.aspx">Penelitian atau Publikasi dengan PT/Pihak Luar</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Lembaga Kemahasiswaan -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Lembaga Kemahasiswaan</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_lembaga_kemahasiswaan/pkm_mahasiswa.aspx">PKM Mahasiswa</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_lembaga_kemahasiswaan/pkm_dosen.aspx">PKM Dosen</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_lembaga_kemahasiswaan/prestasi.aspx">Prestasi</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_lembaga_kemahasiswaan/tracer.aspx">Tracer</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_lembaga_kemahasiswaan/kegiatan_pelatihan_calon_lulusan.aspx">Kegiatan Pelatihan terhadap Calon Lulusan</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_lembaga_kemahasiswaan/kegiatan_job_fair.aspx">Kegiatan Job Fair</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_lembaga_kemahasiswaan/beasiswa.aspx">Beasiswa</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Kerjasama -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Kerjasama</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_kerjasama/mou.aspx">MoU (Memorandum of Understanding)</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_kerjasama/moa.aspx">MoA (Memorandum of Agreement)</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_kerjasama/instansi_asing.aspx">Instansi Asing</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_kerjasama/mitra.aspx">Mitra</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_kerjasama/pic_mitra.aspx">PIC Mitra</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Mutu -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Mutu</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_mutu/kegiatan_pelatihan.aspx">Kegiatan Pelatihan</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_mutu/survey_kepuasan.aspx">Survey Kepuasan</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Pusdiklat -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Pusdiklat</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_pusdiklat/kegiatan_pelatihan_dosen.aspx">Kegiatan Pelatihan Dosen</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_pusdiklat/kegiatan_pelatihan_mahasiswa.aspx">Kegiatan Pelatihan Mahasiswa</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Prodi -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Prodi</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_prodi/ijin_pembukaan_prodi.aspx">Ijin Pembukaan Prodi</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_prodi/sk_akreditasi.aspx">SK Akreditasi</a></li>
                            </ul>
                        </li>
                        
                        <!-- Data Rektorat -->
                        <li class="dropdown-submenu">
                            <a href="#" class="dropdown-toggle" data-toggle="dropdown">Data Rektorat</a>
                            <ul class="dropdown-menu">
                                <li><a href="/dashboard_pemeringkatan/data_rektorat/sarana_prasarana.aspx">Sarana dan Prasarana</a></li>
                                <li><a href="/dashboard_pemeringkatan/data_rektorat/laporan_anggaran_realisasi.aspx">Laporan Anggaran dan Realisasi</a></li>
                            </ul>
                        </li>
                    </ul>
                </li>
                <% End If %>

                <!-- Menu Master Admin (Only for Admin) -->
                <% If Session("pemerRole") = "admin" Or Session("pemerRole") = "superadmin" Then %>
                <li class="dropdown">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown">
                        Menu Master <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu" role="menu">
                        <% If Session("pemerRole") = "admin" Or Session("pemerRole") = "superadmin" Then %>
                            <li><a href="/dashboard_pemeringkatan/master_operator.aspx">Master Operator</a></li>
                        <% End If %>
                        <li><a href="/dashboard_pemeringkatan/master_data.aspx">Master Data</a></li>
                        <li><a href="/dashboard_pemeringkatan/master_indikator.aspx">Master Indikator</a></li>
                        <li><a href="/dashboard_pemeringkatan/master_lembaga.aspx">Master Lembaga</a></li>
                        <li><a href="/dashboard_pemeringkatan/master_tahun_akademik.aspx">Master Tahun Akademik</a></li>
                        <li><a href="/dashboard_pemeringkatan/master_target_indikator.aspx">Master Target Indikator</a></li>
                    </ul>
                </li>
                <% End If %>
            </ul>

            <!-- Navbar Right Menu -->
            <ul class="nav navbar-nav navbar-right">
                <!-- Ganti Role Dropdown -->
                <% If Session("superAdmin") = "yes" Then %>
                <li class="dropdown">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown">
                        Ganti Role <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu" role="menu">
                        <li>
                            <a href="?switchRole=superadmin">Super Admin</a>
                        </li>
                        <li>
                            <a href="?switchRole=admin">Admin</a>
                        </li>
                        <li>
                            <a href="?switchRole=user">User</a>
                        </li>
                    </ul>
                </li>
                <% End If %>

                <li class="dropdown">
                    <a>Anda login sebagai 
                        <strong>
                            <% If Session("pemerRole") IsNot Nothing Then %>
                                (<%= Session("pemerRole").ToString().ToUpper() %>)
                            <% End If %>
                        </strong>
                    </a>
                </li>
            </ul>
        </div>
    </div>
</nav>