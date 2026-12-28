<?php
// DO NOT EDIT: made by tools/gen_php.py from the C headers.
declare(strict_types=1);

namespace RiceMath\AeroBasic;

use FFI;

/** The functions of the C library, one static method for each C function. */
final class AeroBasic
{
    /** Calls rm_aerobasic_solve_dense. */
    public static function solveDense(array $a, int $n): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aC = Marshal::buffer('double', count($a), $a);
        $out = Marshal::buffer('double', $n);
        $code = $f->rm_aerobasic_solve_dense($aC, count($a), $n, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, $n));
    }

    /** Calls rm_aerobasic_solve_dense_f32. */
    public static function solveDenseF32(array $a, int $n): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aC = Marshal::buffer('float', count($a), $a);
        $out = Marshal::buffer('float', $n);
        $code = $f->rm_aerobasic_solve_dense_f32($aC, count($a), $n, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, $n));
    }

    /** Calls rm_aerobasic_naca4_thickness. */
    public static function naca4Thickness(float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_naca4_thickness($t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_naca4_thickness_f32. */
    public static function naca4ThicknessF32(float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_naca4_thickness_f32($t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_naca4_camber. */
    public static function naca4Camber(float $m, float $p, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca4_camber($m, $p, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca4_camber_f32. */
    public static function naca4CamberF32(float $m, float $p, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca4_camber_f32($m, $p, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca4_surface. */
    public static function naca4Surface(float $m, float $p, float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 4);
        $code = $f->rm_aerobasic_naca4_surface($m, $p, $t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_naca4_surface_f32. */
    public static function naca4SurfaceF32(float $m, float $p, float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 4);
        $code = $f->rm_aerobasic_naca4_surface_f32($m, $p, $t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_naca4_thickness_max. */
    public static function naca4ThicknessMax(float $t, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca4_thickness_max($t, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca4_thickness_max_f32. */
    public static function naca4ThicknessMaxF32(float $t, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca4_thickness_max_f32($t, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_joukowski_point. */
    public static function joukowskiPoint(float $mux, float $muy, float $theta): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_joukowski_point($mux, $muy, $theta, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_joukowski_point_f32. */
    public static function joukowskiPointF32(float $mux, float $muy, float $theta): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_joukowski_point_f32($mux, $muy, $theta, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_joukowski_lift. */
    public static function joukowskiLift(float $mux, float $muy, float $alpha): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 3);
        $code = $f->rm_aerobasic_joukowski_lift($mux, $muy, $alpha, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_joukowski_lift_f32. */
    public static function joukowskiLiftF32(float $mux, float $muy, float $alpha): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 3);
        $code = $f->rm_aerobasic_joukowski_lift_f32($mux, $muy, $alpha, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_joukowski_cp. */
    public static function joukowskiCp(float $mux, float $muy, float $alpha, float $theta): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_joukowski_cp($mux, $muy, $alpha, $theta, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_joukowski_cp_f32. */
    public static function joukowskiCpF32(float $mux, float $muy, float $alpha, float $theta): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_joukowski_cp_f32($mux, $muy, $alpha, $theta, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_lifting_line. */
    public static function liftingLine(float $aspectRatio, float $taper, float $alphaRoot, float $washout, float $a0, int $n, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $workC = Marshal::buffer('double', count($work), $work);
        $out = Marshal::buffer('double', 3);
        $code = $f->rm_aerobasic_lifting_line($aspectRatio, $taper, $alphaRoot, $washout, $a0, $n, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_lifting_line_f32. */
    public static function liftingLineF32(float $aspectRatio, float $taper, float $alphaRoot, float $washout, float $a0, int $n, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $workC = Marshal::buffer('float', count($work), $work);
        $out = Marshal::buffer('float', 3);
        $code = $f->rm_aerobasic_lifting_line_f32($aspectRatio, $taper, $alphaRoot, $washout, $a0, $n, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_elliptic_wing. */
    public static function ellipticWing(float $aspectRatio, float $a0, float $alpha): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_elliptic_wing($aspectRatio, $a0, $alpha, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_elliptic_wing_f32. */
    public static function ellipticWingF32(float $aspectRatio, float $a0, float $alpha): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_elliptic_wing_f32($aspectRatio, $a0, $alpha, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca5_constants. */
    public static function naca5Constants(float $designCl, float $p): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca5_constants($designCl, $p, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca5_constants_f32. */
    public static function naca5ConstantsF32(float $designCl, float $p): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca5_constants_f32($designCl, $p, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca5_camber. */
    public static function naca5Camber(float $designCl, float $p, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca5_camber($designCl, $p, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca5_camber_f32. */
    public static function naca5CamberF32(float $designCl, float $p, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca5_camber_f32($designCl, $p, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca5_surface. */
    public static function naca5Surface(float $designCl, float $p, float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 4);
        $code = $f->rm_aerobasic_naca5_surface($designCl, $p, $t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_naca5_surface_f32. */
    public static function naca5SurfaceF32(float $designCl, float $p, float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 4);
        $code = $f->rm_aerobasic_naca5_surface_f32($designCl, $p, $t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_naca4_nodes. */
    public static function naca4Nodes(float $m, float $p, float $t, int $te, int $outLen): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2 * $outLen);
        $code = $f->rm_aerobasic_naca4_nodes($m, $p, $t, $te, $out, $outLen, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2 * $outLen));
    }

    /** Calls rm_aerobasic_naca4_nodes_f32. */
    public static function naca4NodesF32(float $m, float $p, float $t, int $te, int $outLen): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2 * $outLen);
        $code = $f->rm_aerobasic_naca4_nodes_f32($m, $p, $t, $te, $out, $outLen, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2 * $outLen));
    }

    /** Calls rm_aerobasic_hess_smith. */
    public static function hessSmith(array $nodes, float $alpha, array $work, array $cp): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $nodesC = Marshal::buffer('double', count($nodes), $nodes);
        $workC = Marshal::buffer('double', count($work), $work);
        $cpC = Marshal::buffer('double', count($cp), $cp);
        $out = Marshal::buffer('double', 3);
        $code = $f->rm_aerobasic_hess_smith($nodesC, intdiv(count($nodes), 2), $alpha, $workC, count($work), $cpC, count($cp), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3), ['cp' => Marshal::read($cpC, count($cp))]);
    }

    /** Calls rm_aerobasic_hess_smith_f32. */
    public static function hessSmithF32(array $nodes, float $alpha, array $work, array $cp): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $nodesC = Marshal::buffer('float', count($nodes), $nodes);
        $workC = Marshal::buffer('float', count($work), $work);
        $cpC = Marshal::buffer('float', count($cp), $cp);
        $out = Marshal::buffer('float', 3);
        $code = $f->rm_aerobasic_hess_smith_f32($nodesC, intdiv(count($nodes), 2), $alpha, $workC, count($work), $cpC, count($cp), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3), ['cp' => Marshal::read($cpC, count($cp))]);
    }

    /** Calls rm_aerobasic_naca5_reflex_constants. */
    public static function naca5ReflexConstants(int $designation): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 3);
        $code = $f->rm_aerobasic_naca5_reflex_constants($designation, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_naca5_reflex_constants_f32. */
    public static function naca5ReflexConstantsF32(int $designation): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 3);
        $code = $f->rm_aerobasic_naca5_reflex_constants_f32($designation, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_naca5_reflex_camber. */
    public static function naca5ReflexCamber(int $designation, float $designCl, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca5_reflex_camber($designation, $designCl, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca5_reflex_camber_f32. */
    public static function naca5ReflexCamberF32(int $designation, float $designCl, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca5_reflex_camber_f32($designation, $designCl, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca5_reflex_surface. */
    public static function naca5ReflexSurface(int $designation, float $designCl, float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 4);
        $code = $f->rm_aerobasic_naca5_reflex_surface($designation, $designCl, $t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_naca5_reflex_surface_f32. */
    public static function naca5ReflexSurfaceF32(int $designation, float $designCl, float $t, float $x, int $te): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 4);
        $code = $f->rm_aerobasic_naca5_reflex_surface_f32($designation, $designCl, $t, $x, $te, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_naca6_mean_line. */
    public static function naca6MeanLine(float $a, float $designCl, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca6_mean_line($a, $designCl, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca6_mean_line_f32. */
    public static function naca6MeanLineF32(float $a, float $designCl, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca6_mean_line_f32($a, $designCl, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca6_mean_line_g_h. */
    public static function naca6MeanLineGH(float $a): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca6_mean_line_g_h($a, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca6_mean_line_g_h_f32. */
    public static function naca6MeanLineGHF32(float $a): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca6_mean_line_g_h_f32($a, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca6_thickness. */
    public static function naca6Thickness(int $family, float $t, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_naca6_thickness($family, $t, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca6_thickness_f32. */
    public static function naca6ThicknessF32(int $family, float $t, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_naca6_thickness_f32($family, $t, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_naca6_thickness_max. */
    public static function naca6ThicknessMax(int $family): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_naca6_thickness_max($family, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_naca6_thickness_max_f32. */
    public static function naca6ThicknessMaxF32(int $family): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_naca6_thickness_max_f32($family, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_naca6_leading_edge_radius. */
    public static function naca6LeadingEdgeRadius(int $family, float $t): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_naca6_leading_edge_radius($family, $t, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_naca6_leading_edge_radius_f32. */
    public static function naca6LeadingEdgeRadiusF32(int $family, float $t): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_naca6_leading_edge_radius_f32($family, $t, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_naca6_surface. */
    public static function naca6Surface(int $family, float $t, float $a, float $designCl, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 4);
        $code = $f->rm_aerobasic_naca6_surface($family, $t, $a, $designCl, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_naca6_surface_f32. */
    public static function naca6SurfaceF32(int $family, float $t, float $a, float $designCl, float $x): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 4);
        $code = $f->rm_aerobasic_naca6_surface_f32($family, $t, $a, $designCl, $x, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_thin_naca4. */
    public static function thinNaca4(float $m, float $p, float $alpha): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 4);
        $code = $f->rm_aerobasic_thin_naca4($m, $p, $alpha, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_thin_naca4_f32. */
    public static function thinNaca4F32(float $m, float $p, float $alpha): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 4);
        $code = $f->rm_aerobasic_thin_naca4_f32($m, $p, $alpha, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_thin_naca4_fourier. */
    public static function thinNaca4Fourier(float $m, float $p, int $n): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_thin_naca4_fourier($m, $p, $n, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thin_naca4_fourier_f32. */
    public static function thinNaca4FourierF32(float $m, float $p, int $n): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_thin_naca4_fourier_f32($m, $p, $n, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_vlm. */
    public static function vlm(float $aspectRatio, float $taper, float $sweep, float $alpha, int $n, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $workC = Marshal::buffer('double', count($work), $work);
        $out = Marshal::buffer('double', 2);
        $code = $f->rm_aerobasic_vlm($aspectRatio, $taper, $sweep, $alpha, $n, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_vlm_f32. */
    public static function vlmF32(float $aspectRatio, float $taper, float $sweep, float $alpha, int $n, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $workC = Marshal::buffer('float', count($work), $work);
        $out = Marshal::buffer('float', 2);
        $code = $f->rm_aerobasic_vlm_f32($aspectRatio, $taper, $sweep, $alpha, $n, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 2));
    }

    /** Calls rm_aerobasic_thwaites_theta. */
    public static function thwaitesTheta(array $x, array $u, float $nu): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $xC = Marshal::buffer('double', count($x), $x);
        $uC = Marshal::buffer('double', count($u), $u);
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_thwaites_theta($xC, $uC, count($x), $nu, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thwaites_theta_f32. */
    public static function thwaitesThetaF32(array $x, array $u, float $nu): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $xC = Marshal::buffer('float', count($x), $x);
        $uC = Marshal::buffer('float', count($u), $u);
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_thwaites_theta_f32($xC, $uC, count($x), $nu, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thwaites_lambda. */
    public static function thwaitesLambda(float $theta, float $nu, float $dudx): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_thwaites_lambda($theta, $nu, $dudx, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thwaites_lambda_f32. */
    public static function thwaitesLambdaF32(float $theta, float $nu, float $dudx): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_thwaites_lambda_f32($theta, $nu, $dudx, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thwaites_l_cb. */
    public static function thwaitesLCb(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_thwaites_l_cb($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thwaites_l_cb_f32. */
    public static function thwaitesLCbF32(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_thwaites_l_cb_f32($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thwaites_h_cb. */
    public static function thwaitesHCb(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_thwaites_h_cb($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_thwaites_h_cb_f32. */
    public static function thwaitesHCbF32(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_thwaites_h_cb_f32($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kp_delta_star_ratio. */
    public static function kpDeltaStarRatio(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_kp_delta_star_ratio($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kp_delta_star_ratio_f32. */
    public static function kpDeltaStarRatioF32(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_kp_delta_star_ratio_f32($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kp_theta_ratio. */
    public static function kpThetaRatio(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_kp_theta_ratio($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kp_theta_ratio_f32. */
    public static function kpThetaRatioF32(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_kp_theta_ratio_f32($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kp_wall_shear_parameter. */
    public static function kpWallShearParameter(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_kp_wall_shear_parameter($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kp_wall_shear_parameter_f32. */
    public static function kpWallShearParameterF32(float $lambda): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_kp_wall_shear_parameter_f32($lambda, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_head_h1_cb. */
    public static function headH1Cb(float $h): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_head_h1_cb($h, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_head_h1_cb_f32. */
    public static function headH1CbF32(float $h): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_head_h1_cb_f32($h, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_head_entrainment_f_cb. */
    public static function headEntrainmentFCb(float $h1): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_head_entrainment_f_cb($h1, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_head_entrainment_f_cb_f32. */
    public static function headEntrainmentFCbF32(float $h1): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_head_entrainment_f_cb_f32($h1, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_ludwieg_tillmann_cf. */
    public static function ludwiegTillmannCf(float $h, float $reTheta): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_ludwieg_tillmann_cf($h, $reTheta, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_ludwieg_tillmann_cf_f32. */
    public static function ludwiegTillmannCfF32(float $h, float $reTheta): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_ludwieg_tillmann_cf_f32($h, $reTheta, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_vlm_general. */
    public static function vlmGeneral(float $aspectRatio, float $taper, float $sweep, float $alpha, int $strips, int $rows, int $spacing, float $dihedral, array $camberSlope, array $momentRef, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $camberSlopeC = Marshal::buffer('double', count($camberSlope), $camberSlope);
        $momentRefC = Marshal::buffer('double', count($momentRef), $momentRef);
        $workC = Marshal::buffer('double', count($work), $work);
        $out = Marshal::buffer('double', 3);
        $code = $f->rm_aerobasic_vlm_general($aspectRatio, $taper, $sweep, $alpha, $strips, $rows, $spacing, $dihedral, $camberSlopeC, count($camberSlope), $momentRefC, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_vlm_general_f32. */
    public static function vlmGeneralF32(float $aspectRatio, float $taper, float $sweep, float $alpha, int $strips, int $rows, int $spacing, float $dihedral, array $camberSlope, array $momentRef, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $camberSlopeC = Marshal::buffer('float', count($camberSlope), $camberSlope);
        $momentRefC = Marshal::buffer('float', count($momentRef), $momentRef);
        $workC = Marshal::buffer('float', count($work), $work);
        $out = Marshal::buffer('float', 3);
        $code = $f->rm_aerobasic_vlm_general_f32($aspectRatio, $taper, $sweep, $alpha, $strips, $rows, $spacing, $dihedral, $camberSlopeC, count($camberSlope), $momentRefC, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_lifting_line_general. */
    public static function liftingLineGeneral(float $aspectRatio, float $taper, array $alpha, float $a0, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $alphaC = Marshal::buffer('double', count($alpha), $alpha);
        $workC = Marshal::buffer('double', count($work), $work);
        $out = Marshal::buffer('double', 3);
        $code = $f->rm_aerobasic_lifting_line_general($aspectRatio, $taper, $alphaC, count($alpha), $a0, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_lifting_line_general_f32. */
    public static function liftingLineGeneralF32(float $aspectRatio, float $taper, array $alpha, float $a0, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $alphaC = Marshal::buffer('float', count($alpha), $alpha);
        $workC = Marshal::buffer('float', count($work), $work);
        $out = Marshal::buffer('float', 3);
        $code = $f->rm_aerobasic_lifting_line_general_f32($aspectRatio, $taper, $alphaC, count($alpha), $a0, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_lifting_line_nonlinear. */
    public static function liftingLineNonlinear(float $aspectRatio, float $taper, array $alpha, callable $section, float $damping, float $tolerance, int $maxSteps, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $alphaC = Marshal::buffer('double', count($alpha), $alpha);
        $workC = Marshal::buffer('double', count($work), $work);
        $out = Marshal::buffer('double', 3);
        $code = $f->rm_aerobasic_lifting_line_nonlinear($aspectRatio, $taper, $alphaC, count($alpha), \Closure::fromCallable($section), null, $damping, $tolerance, $maxSteps, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_lifting_line_nonlinear_f32. */
    public static function liftingLineNonlinearF32(float $aspectRatio, float $taper, array $alpha, callable $section, float $damping, float $tolerance, int $maxSteps, array $work): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $alphaC = Marshal::buffer('float', count($alpha), $alpha);
        $workC = Marshal::buffer('float', count($work), $work);
        $out = Marshal::buffer('float', 3);
        $code = $f->rm_aerobasic_lifting_line_nonlinear_f32($aspectRatio, $taper, $alphaC, count($alpha), \Closure::fromCallable($section), null, $damping, $tolerance, $maxSteps, $workC, count($work), $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 3));
    }

    /** Calls rm_aerobasic_standard_atmosphere. */
    public static function standardAtmosphere(float $h): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 4);
        $code = $f->rm_aerobasic_standard_atmosphere($h, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_standard_atmosphere_f32. */
    public static function standardAtmosphereF32(float $h): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 4);
        $code = $f->rm_aerobasic_standard_atmosphere_f32($h, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 4));
    }

    /** Calls rm_aerobasic_geopotential_altitude. */
    public static function geopotentialAltitude(float $z, float $r0): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_geopotential_altitude($z, $r0, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_geopotential_altitude_f32. */
    public static function geopotentialAltitudeF32(float $z, float $r0): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_geopotential_altitude_f32($z, $r0, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_geometric_altitude. */
    public static function geometricAltitude(float $h, float $r0): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_geometric_altitude($h, $r0, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_geometric_altitude_f32. */
    public static function geometricAltitudeF32(float $h, float $r0): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_geometric_altitude_f32($h, $r0, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_pressure_altitude. */
    public static function pressureAltitude(float $p): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_pressure_altitude($p, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_pressure_altitude_f32. */
    public static function pressureAltitudeF32(float $p): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_pressure_altitude_f32($p, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_density_altitude. */
    public static function densityAltitude(float $rho): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_density_altitude($rho, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_density_altitude_f32. */
    public static function densityAltitudeF32(float $rho): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_density_altitude_f32($rho, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_prandtl_glauert. */
    public static function prandtlGlauert(float $value, float $mach): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_prandtl_glauert($value, $mach, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_prandtl_glauert_f32. */
    public static function prandtlGlauertF32(float $value, float $mach): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_prandtl_glauert_f32($value, $mach, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_impact_pressure_gamma. */
    public static function impactPressureGamma(float $mach, float $staticPressure, float $gamma): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_impact_pressure_gamma($mach, $staticPressure, $gamma, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_impact_pressure_gamma_f32. */
    public static function impactPressureGammaF32(float $mach, float $staticPressure, float $gamma): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_impact_pressure_gamma_f32($mach, $staticPressure, $gamma, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_impact_pressure. */
    public static function impactPressure(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_impact_pressure($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_impact_pressure_f32. */
    public static function impactPressureF32(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_impact_pressure_f32($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_impact_pressure_gamma. */
    public static function machFromImpactPressureGamma(float $qc, float $staticPressure, float $gamma): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_mach_from_impact_pressure_gamma($qc, $staticPressure, $gamma, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_impact_pressure_gamma_f32. */
    public static function machFromImpactPressureGammaF32(float $qc, float $staticPressure, float $gamma): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_mach_from_impact_pressure_gamma_f32($qc, $staticPressure, $gamma, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_impact_pressure. */
    public static function machFromImpactPressure(float $qc, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_mach_from_impact_pressure($qc, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_impact_pressure_f32. */
    public static function machFromImpactPressureF32(float $qc, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_mach_from_impact_pressure_f32($qc, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_mach. */
    public static function casFromMach(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_cas_from_mach($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_mach_f32. */
    public static function casFromMachF32(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_cas_from_mach_f32($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_cas. */
    public static function machFromCas(float $cas, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_mach_from_cas($cas, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_cas_f32. */
    public static function machFromCasF32(float $cas, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_mach_from_cas_f32($cas, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_mach. */
    public static function tasFromMach(float $mach, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_tas_from_mach($mach, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_mach_f32. */
    public static function tasFromMachF32(float $mach, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_tas_from_mach_f32($mach, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_tas. */
    public static function machFromTas(float $tas, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_mach_from_tas($tas, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_tas_f32. */
    public static function machFromTasF32(float $tas, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_mach_from_tas_f32($tas, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_tas. */
    public static function casFromTas(float $tas, float $staticPressure, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_cas_from_tas($tas, $staticPressure, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_tas_f32. */
    public static function casFromTasF32(float $tas, float $staticPressure, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_cas_from_tas_f32($tas, $staticPressure, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_cas. */
    public static function tasFromCas(float $cas, float $staticPressure, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_tas_from_cas($cas, $staticPressure, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_cas_f32. */
    public static function tasFromCasF32(float $cas, float $staticPressure, float $temperature): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_tas_from_cas_f32($cas, $staticPressure, $temperature, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_mach. */
    public static function easFromMach(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_eas_from_mach($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_mach_f32. */
    public static function easFromMachF32(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_eas_from_mach_f32($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_tas. */
    public static function easFromTas(float $tas, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_eas_from_tas($tas, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_tas_f32. */
    public static function easFromTasF32(float $tas, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_eas_from_tas_f32($tas, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_eas. */
    public static function tasFromEas(float $eas, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_tas_from_eas($eas, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_eas_f32. */
    public static function tasFromEasF32(float $eas, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_tas_from_eas_f32($eas, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_cas. */
    public static function easFromCas(float $cas, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_eas_from_cas($cas, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_cas_f32. */
    public static function easFromCasF32(float $cas, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_eas_from_cas_f32($cas, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure_gamma. */
    public static function dynamicPressureGamma(float $mach, float $staticPressure, float $gamma): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_dynamic_pressure_gamma($mach, $staticPressure, $gamma, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure_gamma_f32. */
    public static function dynamicPressureGammaF32(float $mach, float $staticPressure, float $gamma): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_dynamic_pressure_gamma_f32($mach, $staticPressure, $gamma, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure. */
    public static function dynamicPressure(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_dynamic_pressure($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure_f32. */
    public static function dynamicPressureF32(float $mach, float $staticPressure): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_dynamic_pressure_f32($mach, $staticPressure, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure_from_tas. */
    public static function dynamicPressureFromTas(float $tas, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_dynamic_pressure_from_tas($tas, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure_from_tas_f32. */
    public static function dynamicPressureFromTasF32(float $tas, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_dynamic_pressure_from_tas_f32($tas, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_compressibility_ratio. */
    public static function compressibilityRatio(float $mach): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_compressibility_ratio($mach, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_compressibility_ratio_f32. */
    public static function compressibilityRatioF32(float $mach): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_compressibility_ratio_f32($mach, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_total_temperature. */
    public static function totalTemperature(float $staticTemperature, float $mach, float $recoveryFactor): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_total_temperature($staticTemperature, $mach, $recoveryFactor, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_total_temperature_f32. */
    public static function totalTemperatureF32(float $staticTemperature, float $mach, float $recoveryFactor): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_total_temperature_f32($staticTemperature, $mach, $recoveryFactor, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_static_temperature. */
    public static function staticTemperature(float $totalTemperature, float $mach, float $recoveryFactor): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_static_temperature($totalTemperature, $mach, $recoveryFactor, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_static_temperature_f32. */
    public static function staticTemperatureF32(float $totalTemperature, float $mach, float $recoveryFactor): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_static_temperature_f32($totalTemperature, $mach, $recoveryFactor, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_knots_to_ms. */
    public static function knotsToMs(float $knots): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_knots_to_ms($knots, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_knots_to_ms_f32. */
    public static function knotsToMsF32(float $knots): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_knots_to_ms_f32($knots, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_feet_to_m. */
    public static function feetToM(float $feet): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_feet_to_m($feet, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_feet_to_m_f32. */
    public static function feetToMF32(float $feet): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_feet_to_m_f32($feet, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_impact_pressure_at_altitude. */
    public static function impactPressureAtAltitude(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_impact_pressure_at_altitude($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_impact_pressure_at_altitude_f32. */
    public static function impactPressureAtAltitudeF32(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_impact_pressure_at_altitude_f32($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_mach_at_altitude. */
    public static function casFromMachAtAltitude(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_cas_from_mach_at_altitude($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_mach_at_altitude_f32. */
    public static function casFromMachAtAltitudeF32(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_cas_from_mach_at_altitude_f32($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_cas_at_altitude. */
    public static function machFromCasAtAltitude(float $cas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_mach_from_cas_at_altitude($cas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_mach_from_cas_at_altitude_f32. */
    public static function machFromCasAtAltitudeF32(float $cas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_mach_from_cas_at_altitude_f32($cas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_mach_at_altitude. */
    public static function tasFromMachAtAltitude(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_tas_from_mach_at_altitude($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_mach_at_altitude_f32. */
    public static function tasFromMachAtAltitudeF32(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_tas_from_mach_at_altitude_f32($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_cas_at_altitude. */
    public static function tasFromCasAtAltitude(float $cas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_tas_from_cas_at_altitude($cas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_tas_from_cas_at_altitude_f32. */
    public static function tasFromCasAtAltitudeF32(float $cas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_tas_from_cas_at_altitude_f32($cas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_tas_at_altitude. */
    public static function casFromTasAtAltitude(float $tas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_cas_from_tas_at_altitude($tas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_cas_from_tas_at_altitude_f32. */
    public static function casFromTasAtAltitudeF32(float $tas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_cas_from_tas_at_altitude_f32($tas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_cas_at_altitude. */
    public static function easFromCasAtAltitude(float $cas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_eas_from_cas_at_altitude($cas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_eas_from_cas_at_altitude_f32. */
    public static function easFromCasAtAltitudeF32(float $cas, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_eas_from_cas_at_altitude_f32($cas, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure_at_altitude. */
    public static function dynamicPressureAtAltitude(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_dynamic_pressure_at_altitude($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_dynamic_pressure_at_altitude_f32. */
    public static function dynamicPressureAtAltitudeF32(float $mach, float $altitude): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_dynamic_pressure_at_altitude_f32($mach, $altitude, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_sutherland_viscosity. */
    public static function sutherlandViscosity(float $t, float $muRef, float $tRef, float $s): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_sutherland_viscosity($t, $muRef, $tRef, $s, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_sutherland_viscosity_f32. */
    public static function sutherlandViscosityF32(float $t, float $muRef, float $tRef, float $s): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_sutherland_viscosity_f32($t, $muRef, $tRef, $s, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kinematic_viscosity. */
    public static function kinematicViscosity(float $mu, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_kinematic_viscosity($mu, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_kinematic_viscosity_f32. */
    public static function kinematicViscosityF32(float $mu, float $density): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_kinematic_viscosity_f32($mu, $density, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_reynolds_number. */
    public static function reynoldsNumber(float $density, float $speed, float $length, float $mu): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_reynolds_number($density, $speed, $length, $mu, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_reynolds_number_f32. */
    public static function reynoldsNumberF32(float $density, float $speed, float $length, float $mu): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_reynolds_number_f32($density, $speed, $length, $mu, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_reynolds_per_length. */
    public static function reynoldsPerLength(float $mach, float $staticPressure, float $temperature, float $mu): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('double', 1);
        $code = $f->rm_aerobasic_reynolds_per_length($mach, $staticPressure, $temperature, $mu, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_reynolds_per_length_f32. */
    public static function reynoldsPerLengthF32(float $mach, float $staticPressure, float $temperature, float $mu): Values
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $out = Marshal::buffer('float', 1);
        $code = $f->rm_aerobasic_reynolds_per_length_f32($mach, $staticPressure, $temperature, $mu, $out, FFI::addr($d));
        Marshal::check($code, $d);
        return new Values(Marshal::read($out, 1));
    }

    /** Calls rm_aerobasic_error_kind. */
    public static function errorKind(int $code): int
    {
        $f = Library::ffi();
        return $f->rm_aerobasic_error_kind($code);
    }

    /** Calls rm_aerobasic_error_kind_name. */
    public static function errorKindName(int $code): string
    {
        $f = Library::ffi();
        return $f->rm_aerobasic_error_kind_name($code);
    }

    /** Calls rm_aerobasic_version. */
    public static function version(): string
    {
        $f = Library::ffi();
        return $f->rm_aerobasic_version();
    }

    /** Calls rm_aerobasic_thwaites_l_cb_propagate. */
    public static function thwaitesLCbPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thwaites_l_cb_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thwaites_l_cb_propagate_f32. */
    public static function thwaitesLCbPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thwaites_l_cb_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thwaites_h_cb_propagate. */
    public static function thwaitesHCbPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thwaites_h_cb_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thwaites_h_cb_propagate_f32. */
    public static function thwaitesHCbPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thwaites_h_cb_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_kp_delta_star_ratio_propagate. */
    public static function kpDeltaStarRatioPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_kp_delta_star_ratio_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_kp_delta_star_ratio_propagate_f32. */
    public static function kpDeltaStarRatioPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_kp_delta_star_ratio_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_kp_theta_ratio_propagate. */
    public static function kpThetaRatioPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_kp_theta_ratio_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_kp_theta_ratio_propagate_f32. */
    public static function kpThetaRatioPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_kp_theta_ratio_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_kp_wall_shear_parameter_propagate. */
    public static function kpWallShearParameterPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_kp_wall_shear_parameter_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_kp_wall_shear_parameter_propagate_f32. */
    public static function kpWallShearParameterPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_kp_wall_shear_parameter_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_head_h1_cb_propagate. */
    public static function headH1CbPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_head_h1_cb_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_head_h1_cb_propagate_f32. */
    public static function headH1CbPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_head_h1_cb_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_head_entrainment_f_cb_propagate. */
    public static function headEntrainmentFCbPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_head_entrainment_f_cb_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_head_entrainment_f_cb_propagate_f32. */
    public static function headEntrainmentFCbPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_head_entrainment_f_cb_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_ludwieg_tillmann_cf_propagate. */
    public static function ludwiegTillmannCfPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_ludwieg_tillmann_cf_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_ludwieg_tillmann_cf_propagate_f32. */
    public static function ludwiegTillmannCfPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_ludwieg_tillmann_cf_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thwaites_lambda_propagate. */
    public static function thwaitesLambdaPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thwaites_lambda_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thwaites_lambda_propagate_f32. */
    public static function thwaitesLambdaPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thwaites_lambda_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_joukowski_cp_propagate. */
    public static function joukowskiCpPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_joukowski_cp_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_joukowski_cp_propagate_f32. */
    public static function joukowskiCpPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_joukowski_cp_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thin_naca4_fourier_propagate. */
    public static function thinNaca4FourierPropagate(array $values, array $stdDevs, int $n, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thin_naca4_fourier_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], [$n]);
    }

    /** Calls rm_aerobasic_thin_naca4_fourier_propagate_f32. */
    public static function thinNaca4FourierPropagateF32(array $values, array $stdDevs, int $n, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thin_naca4_fourier_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], [$n]);
    }

    /** Calls rm_aerobasic_naca4_thickness_propagate. */
    public static function naca4ThicknessPropagate(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_thickness_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_naca4_thickness_propagate_f32. */
    public static function naca4ThicknessPropagateF32(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_thickness_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_naca4_camber_propagate. */
    public static function naca4CamberPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_camber_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca4_camber_propagate_f32. */
    public static function naca4CamberPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_camber_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca4_surface_propagate. */
    public static function naca4SurfacePropagate(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_surface_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_naca4_surface_propagate_f32. */
    public static function naca4SurfacePropagateF32(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_surface_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_naca4_thickness_max_propagate. */
    public static function naca4ThicknessMaxPropagate(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_thickness_max_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_naca4_thickness_max_propagate_f32. */
    public static function naca4ThicknessMaxPropagateF32(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca4_thickness_max_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_joukowski_point_propagate. */
    public static function joukowskiPointPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_joukowski_point_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_joukowski_point_propagate_f32. */
    public static function joukowskiPointPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_joukowski_point_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_joukowski_lift_propagate. */
    public static function joukowskiLiftPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_joukowski_lift_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_joukowski_lift_propagate_f32. */
    public static function joukowskiLiftPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_joukowski_lift_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_elliptic_wing_propagate. */
    public static function ellipticWingPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_elliptic_wing_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_elliptic_wing_propagate_f32. */
    public static function ellipticWingPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_elliptic_wing_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca5_constants_propagate. */
    public static function naca5ConstantsPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_constants_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca5_constants_propagate_f32. */
    public static function naca5ConstantsPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_constants_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca5_camber_propagate. */
    public static function naca5CamberPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_camber_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca5_camber_propagate_f32. */
    public static function naca5CamberPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_camber_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca5_surface_propagate. */
    public static function naca5SurfacePropagate(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_surface_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_naca5_surface_propagate_f32. */
    public static function naca5SurfacePropagateF32(array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_surface_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], [$te]);
    }

    /** Calls rm_aerobasic_naca5_reflex_camber_propagate. */
    public static function naca5ReflexCamberPropagate(int $designation, array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_reflex_camber_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [$designation], []);
    }

    /** Calls rm_aerobasic_naca5_reflex_camber_propagate_f32. */
    public static function naca5ReflexCamberPropagateF32(int $designation, array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_reflex_camber_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [$designation], []);
    }

    /** Calls rm_aerobasic_naca5_reflex_surface_propagate. */
    public static function naca5ReflexSurfacePropagate(int $designation, array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_reflex_surface_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [$designation], [$te]);
    }

    /** Calls rm_aerobasic_naca5_reflex_surface_propagate_f32. */
    public static function naca5ReflexSurfacePropagateF32(int $designation, array $values, array $stdDevs, int $te, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca5_reflex_surface_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [$designation], [$te]);
    }

    /** Calls rm_aerobasic_naca6_mean_line_g_h_propagate. */
    public static function naca6MeanLineGHPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca6_mean_line_g_h_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca6_mean_line_g_h_propagate_f32. */
    public static function naca6MeanLineGHPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca6_mean_line_g_h_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca6_mean_line_propagate. */
    public static function naca6MeanLinePropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca6_mean_line_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_naca6_mean_line_propagate_f32. */
    public static function naca6MeanLinePropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_naca6_mean_line_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thin_naca4_propagate. */
    public static function thinNaca4Propagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thin_naca4_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_thin_naca4_propagate_f32. */
    public static function thinNaca4PropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_thin_naca4_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_mach_from_impact_pressure_propagate. */
    public static function machFromImpactPressurePropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_mach_from_impact_pressure_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_mach_from_impact_pressure_propagate_f32. */
    public static function machFromImpactPressurePropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_mach_from_impact_pressure_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_cas_from_mach_propagate. */
    public static function casFromMachPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_cas_from_mach_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_cas_from_mach_propagate_f32. */
    public static function casFromMachPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_cas_from_mach_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_tas_from_cas_propagate. */
    public static function tasFromCasPropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_tas_from_cas_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_tas_from_cas_propagate_f32. */
    public static function tasFromCasPropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_tas_from_cas_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_total_temperature_propagate. */
    public static function totalTemperaturePropagate(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_total_temperature_propagate', 'double', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aerobasic_total_temperature_propagate_f32. */
    public static function totalTemperaturePropagateF32(array $values, array $stdDevs, ?array $corr = null, bool $gradient = false): Propagated
    {
        return Marshal::propagate('rm_aerobasic_total_temperature_propagate_f32', 'float', 1,
            $values, $stdDevs, $corr, $gradient, [], []);
    }

    /** Calls rm_aero_basic_thwaites_l_cb_u. */
    public static function thwaitesLCbU(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured', $lambda);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_thwaites_l_cb_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_thwaites_l_cb_f32_u. */
    public static function thwaitesLCbF32U(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured_f32', $lambda);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_thwaites_l_cb_f32_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_thwaites_h_cb_u. */
    public static function thwaitesHCbU(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured', $lambda);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_thwaites_h_cb_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_thwaites_h_cb_f32_u. */
    public static function thwaitesHCbF32U(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured_f32', $lambda);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_thwaites_h_cb_f32_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_kp_delta_star_ratio_u. */
    public static function kpDeltaStarRatioU(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured', $lambda);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_kp_delta_star_ratio_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_kp_delta_star_ratio_f32_u. */
    public static function kpDeltaStarRatioF32U(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured_f32', $lambda);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_kp_delta_star_ratio_f32_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_kp_theta_ratio_u. */
    public static function kpThetaRatioU(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured', $lambda);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_kp_theta_ratio_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_kp_theta_ratio_f32_u. */
    public static function kpThetaRatioF32U(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured_f32', $lambda);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_kp_theta_ratio_f32_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_kp_wall_shear_parameter_u. */
    public static function kpWallShearParameterU(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured', $lambda);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_kp_wall_shear_parameter_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_kp_wall_shear_parameter_f32_u. */
    public static function kpWallShearParameterF32U(Measured $lambda): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $lambdaC = Marshal::measured('rm_measured_f32', $lambda);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_kp_wall_shear_parameter_f32_u($lambdaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_head_h1_cb_u. */
    public static function headH1CbU(Measured $h): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $hC = Marshal::measured('rm_measured', $h);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_head_h1_cb_u($hC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_head_h1_cb_f32_u. */
    public static function headH1CbF32U(Measured $h): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $hC = Marshal::measured('rm_measured_f32', $h);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_head_h1_cb_f32_u($hC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_head_entrainment_f_cb_u. */
    public static function headEntrainmentFCbU(Measured $h1): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $h1C = Marshal::measured('rm_measured', $h1);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_head_entrainment_f_cb_u($h1C, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_head_entrainment_f_cb_f32_u. */
    public static function headEntrainmentFCbF32U(Measured $h1): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $h1C = Marshal::measured('rm_measured_f32', $h1);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_head_entrainment_f_cb_f32_u($h1C, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_ludwieg_tillmann_cf_u. */
    public static function ludwiegTillmannCfU(Measured $h, Measured $reTheta): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $hC = Marshal::measured('rm_measured', $h);
        $reThetaC = Marshal::measured('rm_measured', $reTheta);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_ludwieg_tillmann_cf_u($hC, $reThetaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_ludwieg_tillmann_cf_f32_u. */
    public static function ludwiegTillmannCfF32U(Measured $h, Measured $reTheta): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $hC = Marshal::measured('rm_measured_f32', $h);
        $reThetaC = Marshal::measured('rm_measured_f32', $reTheta);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_ludwieg_tillmann_cf_f32_u($hC, $reThetaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_thwaites_lambda_u. */
    public static function thwaitesLambdaU(Measured $theta, Measured $nu, Measured $dudx): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $thetaC = Marshal::measured('rm_measured', $theta);
        $nuC = Marshal::measured('rm_measured', $nu);
        $dudxC = Marshal::measured('rm_measured', $dudx);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_thwaites_lambda_u($thetaC, $nuC, $dudxC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_thwaites_lambda_f32_u. */
    public static function thwaitesLambdaF32U(Measured $theta, Measured $nu, Measured $dudx): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $thetaC = Marshal::measured('rm_measured_f32', $theta);
        $nuC = Marshal::measured('rm_measured_f32', $nu);
        $dudxC = Marshal::measured('rm_measured_f32', $dudx);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_thwaites_lambda_f32_u($thetaC, $nuC, $dudxC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_joukowski_cp_u. */
    public static function joukowskiCpU(Measured $mux, Measured $muy, Measured $alpha, Measured $theta): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $muxC = Marshal::measured('rm_measured', $mux);
        $muyC = Marshal::measured('rm_measured', $muy);
        $alphaC = Marshal::measured('rm_measured', $alpha);
        $thetaC = Marshal::measured('rm_measured', $theta);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_joukowski_cp_u($muxC, $muyC, $alphaC, $thetaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_joukowski_cp_f32_u. */
    public static function joukowskiCpF32U(Measured $mux, Measured $muy, Measured $alpha, Measured $theta): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $muxC = Marshal::measured('rm_measured_f32', $mux);
        $muyC = Marshal::measured('rm_measured_f32', $muy);
        $alphaC = Marshal::measured('rm_measured_f32', $alpha);
        $thetaC = Marshal::measured('rm_measured_f32', $theta);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_joukowski_cp_f32_u($muxC, $muyC, $alphaC, $thetaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_thin_naca4_fourier_u. */
    public static function thinNaca4FourierU(Measured $m, Measured $p, int $n): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured', $m);
        $pC = Marshal::measured('rm_measured', $p);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_thin_naca4_fourier_u($mC, $pC, $n, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_thin_naca4_fourier_f32_u. */
    public static function thinNaca4FourierF32U(Measured $m, Measured $p, int $n): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured_f32', $m);
        $pC = Marshal::measured('rm_measured_f32', $p);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_thin_naca4_fourier_f32_u($mC, $pC, $n, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_naca4_thickness_u. */
    public static function naca4ThicknessU(Measured $t, Measured $x, int $te): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $tC = Marshal::measured('rm_measured', $t);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_naca4_thickness_u($tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_naca4_thickness_f32_u. */
    public static function naca4ThicknessF32U(Measured $t, Measured $x, int $te): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $tC = Marshal::measured('rm_measured_f32', $t);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_naca4_thickness_f32_u($tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_naca4_camber_u. */
    public static function naca4CamberU(Measured $m, Measured $p, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured', $m);
        $pC = Marshal::measured('rm_measured', $p);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca4_camber_result');
        $code = $f->rm_aero_basic_naca4_camber_u($mC, $pC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_naca4_camber_f32_u. */
    public static function naca4CamberF32U(Measured $m, Measured $p, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured_f32', $m);
        $pC = Marshal::measured('rm_measured_f32', $p);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca4_camber_result_f32');
        $code = $f->rm_aero_basic_naca4_camber_f32_u($mC, $pC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_naca4_surface_u. */
    public static function naca4SurfaceU(Measured $m, Measured $p, Measured $t, Measured $x, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured', $m);
        $pC = Marshal::measured('rm_measured', $p);
        $tC = Marshal::measured('rm_measured', $t);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca4_surface_result');
        $code = $f->rm_aero_basic_naca4_surface_u($mC, $pC, $tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['xu', 'yu', 'xl', 'yl']);
    }

    /** Calls rm_aero_basic_naca4_surface_f32_u. */
    public static function naca4SurfaceF32U(Measured $m, Measured $p, Measured $t, Measured $x, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured_f32', $m);
        $pC = Marshal::measured('rm_measured_f32', $p);
        $tC = Marshal::measured('rm_measured_f32', $t);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca4_surface_result_f32');
        $code = $f->rm_aero_basic_naca4_surface_f32_u($mC, $pC, $tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['xu', 'yu', 'xl', 'yl']);
    }

    /** Calls rm_aero_basic_naca4_thickness_max_u. */
    public static function naca4ThicknessMaxU(Measured $t, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $tC = Marshal::measured('rm_measured', $t);
        $out = Library::ffi()->new('rm_aero_basic_naca4_thickness_max_result');
        $code = $f->rm_aero_basic_naca4_thickness_max_u($tC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['x', 'y']);
    }

    /** Calls rm_aero_basic_naca4_thickness_max_f32_u. */
    public static function naca4ThicknessMaxF32U(Measured $t, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $tC = Marshal::measured('rm_measured_f32', $t);
        $out = Library::ffi()->new('rm_aero_basic_naca4_thickness_max_result_f32');
        $code = $f->rm_aero_basic_naca4_thickness_max_f32_u($tC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['x', 'y']);
    }

    /** Calls rm_aero_basic_joukowski_point_u. */
    public static function joukowskiPointU(Measured $mux, Measured $muy, Measured $theta): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $muxC = Marshal::measured('rm_measured', $mux);
        $muyC = Marshal::measured('rm_measured', $muy);
        $thetaC = Marshal::measured('rm_measured', $theta);
        $out = Library::ffi()->new('rm_aero_basic_joukowski_point_result');
        $code = $f->rm_aero_basic_joukowski_point_u($muxC, $muyC, $thetaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['x', 'y']);
    }

    /** Calls rm_aero_basic_joukowski_point_f32_u. */
    public static function joukowskiPointF32U(Measured $mux, Measured $muy, Measured $theta): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $muxC = Marshal::measured('rm_measured_f32', $mux);
        $muyC = Marshal::measured('rm_measured_f32', $muy);
        $thetaC = Marshal::measured('rm_measured_f32', $theta);
        $out = Library::ffi()->new('rm_aero_basic_joukowski_point_result_f32');
        $code = $f->rm_aero_basic_joukowski_point_f32_u($muxC, $muyC, $thetaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['x', 'y']);
    }

    /** Calls rm_aero_basic_joukowski_lift_u. */
    public static function joukowskiLiftU(Measured $mux, Measured $muy, Measured $alpha): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $muxC = Marshal::measured('rm_measured', $mux);
        $muyC = Marshal::measured('rm_measured', $muy);
        $alphaC = Marshal::measured('rm_measured', $alpha);
        $out = Library::ffi()->new('rm_aero_basic_joukowski_lift_result');
        $code = $f->rm_aero_basic_joukowski_lift_u($muxC, $muyC, $alphaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['cl', 'chord', 'gamma']);
    }

    /** Calls rm_aero_basic_joukowski_lift_f32_u. */
    public static function joukowskiLiftF32U(Measured $mux, Measured $muy, Measured $alpha): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $muxC = Marshal::measured('rm_measured_f32', $mux);
        $muyC = Marshal::measured('rm_measured_f32', $muy);
        $alphaC = Marshal::measured('rm_measured_f32', $alpha);
        $out = Library::ffi()->new('rm_aero_basic_joukowski_lift_result_f32');
        $code = $f->rm_aero_basic_joukowski_lift_f32_u($muxC, $muyC, $alphaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['cl', 'chord', 'gamma']);
    }

    /** Calls rm_aero_basic_elliptic_wing_u. */
    public static function ellipticWingU(Measured $aspectRatio, Measured $a0, Measured $alpha): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aspectRatioC = Marshal::measured('rm_measured', $aspectRatio);
        $a0C = Marshal::measured('rm_measured', $a0);
        $alphaC = Marshal::measured('rm_measured', $alpha);
        $out = Library::ffi()->new('rm_aero_basic_elliptic_wing_result');
        $code = $f->rm_aero_basic_elliptic_wing_u($aspectRatioC, $a0C, $alphaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['cl', 'cdi']);
    }

    /** Calls rm_aero_basic_elliptic_wing_f32_u. */
    public static function ellipticWingF32U(Measured $aspectRatio, Measured $a0, Measured $alpha): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aspectRatioC = Marshal::measured('rm_measured_f32', $aspectRatio);
        $a0C = Marshal::measured('rm_measured_f32', $a0);
        $alphaC = Marshal::measured('rm_measured_f32', $alpha);
        $out = Library::ffi()->new('rm_aero_basic_elliptic_wing_result_f32');
        $code = $f->rm_aero_basic_elliptic_wing_f32_u($aspectRatioC, $a0C, $alphaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['cl', 'cdi']);
    }

    /** Calls rm_aero_basic_naca5_constants_u. */
    public static function naca5ConstantsU(Measured $designCl, Measured $p): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured', $designCl);
        $pC = Marshal::measured('rm_measured', $p);
        $out = Library::ffi()->new('rm_aero_basic_naca5_constants_result');
        $code = $f->rm_aero_basic_naca5_constants_u($designClC, $pC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['m', 'k1']);
    }

    /** Calls rm_aero_basic_naca5_constants_f32_u. */
    public static function naca5ConstantsF32U(Measured $designCl, Measured $p): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured_f32', $designCl);
        $pC = Marshal::measured('rm_measured_f32', $p);
        $out = Library::ffi()->new('rm_aero_basic_naca5_constants_result_f32');
        $code = $f->rm_aero_basic_naca5_constants_f32_u($designClC, $pC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['m', 'k1']);
    }

    /** Calls rm_aero_basic_naca5_camber_u. */
    public static function naca5CamberU(Measured $designCl, Measured $p, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured', $designCl);
        $pC = Marshal::measured('rm_measured', $p);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_camber_result');
        $code = $f->rm_aero_basic_naca5_camber_u($designClC, $pC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_naca5_camber_f32_u. */
    public static function naca5CamberF32U(Measured $designCl, Measured $p, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured_f32', $designCl);
        $pC = Marshal::measured('rm_measured_f32', $p);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_camber_result_f32');
        $code = $f->rm_aero_basic_naca5_camber_f32_u($designClC, $pC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_naca5_surface_u. */
    public static function naca5SurfaceU(Measured $designCl, Measured $p, Measured $t, Measured $x, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured', $designCl);
        $pC = Marshal::measured('rm_measured', $p);
        $tC = Marshal::measured('rm_measured', $t);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_surface_result');
        $code = $f->rm_aero_basic_naca5_surface_u($designClC, $pC, $tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['xu', 'yu', 'xl', 'yl']);
    }

    /** Calls rm_aero_basic_naca5_surface_f32_u. */
    public static function naca5SurfaceF32U(Measured $designCl, Measured $p, Measured $t, Measured $x, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured_f32', $designCl);
        $pC = Marshal::measured('rm_measured_f32', $p);
        $tC = Marshal::measured('rm_measured_f32', $t);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_surface_result_f32');
        $code = $f->rm_aero_basic_naca5_surface_f32_u($designClC, $pC, $tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['xu', 'yu', 'xl', 'yl']);
    }

    /** Calls rm_aero_basic_naca5_reflex_camber_u. */
    public static function naca5ReflexCamberU(int $designation, Measured $designCl, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured', $designCl);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_reflex_camber_result');
        $code = $f->rm_aero_basic_naca5_reflex_camber_u($designation, $designClC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_naca5_reflex_camber_f32_u. */
    public static function naca5ReflexCamberF32U(int $designation, Measured $designCl, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured_f32', $designCl);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_reflex_camber_result_f32');
        $code = $f->rm_aero_basic_naca5_reflex_camber_f32_u($designation, $designClC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_naca5_reflex_surface_u. */
    public static function naca5ReflexSurfaceU(int $designation, Measured $designCl, Measured $t, Measured $x, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured', $designCl);
        $tC = Marshal::measured('rm_measured', $t);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_reflex_surface_result');
        $code = $f->rm_aero_basic_naca5_reflex_surface_u($designation, $designClC, $tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['xu', 'yu', 'xl', 'yl']);
    }

    /** Calls rm_aero_basic_naca5_reflex_surface_f32_u. */
    public static function naca5ReflexSurfaceF32U(int $designation, Measured $designCl, Measured $t, Measured $x, int $te): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $designClC = Marshal::measured('rm_measured_f32', $designCl);
        $tC = Marshal::measured('rm_measured_f32', $t);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca5_reflex_surface_result_f32');
        $code = $f->rm_aero_basic_naca5_reflex_surface_f32_u($designation, $designClC, $tC, $xC, $te, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['xu', 'yu', 'xl', 'yl']);
    }

    /** Calls rm_aero_basic_naca6_mean_line_g_h_u. */
    public static function naca6MeanLineGHU(Measured $a): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aC = Marshal::measured('rm_measured', $a);
        $out = Library::ffi()->new('rm_aero_basic_naca6_mean_line_g_h_result');
        $code = $f->rm_aero_basic_naca6_mean_line_g_h_u($aC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['g', 'h']);
    }

    /** Calls rm_aero_basic_naca6_mean_line_g_h_f32_u. */
    public static function naca6MeanLineGHF32U(Measured $a): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aC = Marshal::measured('rm_measured_f32', $a);
        $out = Library::ffi()->new('rm_aero_basic_naca6_mean_line_g_h_result_f32');
        $code = $f->rm_aero_basic_naca6_mean_line_g_h_f32_u($aC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['g', 'h']);
    }

    /** Calls rm_aero_basic_naca6_mean_line_u. */
    public static function naca6MeanLineU(Measured $a, Measured $designCl, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aC = Marshal::measured('rm_measured', $a);
        $designClC = Marshal::measured('rm_measured', $designCl);
        $xC = Marshal::measured('rm_measured', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca6_mean_line_result');
        $code = $f->rm_aero_basic_naca6_mean_line_u($aC, $designClC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_naca6_mean_line_f32_u. */
    public static function naca6MeanLineF32U(Measured $a, Measured $designCl, Measured $x): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $aC = Marshal::measured('rm_measured_f32', $a);
        $designClC = Marshal::measured('rm_measured_f32', $designCl);
        $xC = Marshal::measured('rm_measured_f32', $x);
        $out = Library::ffi()->new('rm_aero_basic_naca6_mean_line_result_f32');
        $code = $f->rm_aero_basic_naca6_mean_line_f32_u($aC, $designClC, $xC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['yc', 'slope']);
    }

    /** Calls rm_aero_basic_thin_naca4_u. */
    public static function thinNaca4U(Measured $m, Measured $p, Measured $alpha): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured', $m);
        $pC = Marshal::measured('rm_measured', $p);
        $alphaC = Marshal::measured('rm_measured', $alpha);
        $out = Library::ffi()->new('rm_aero_basic_thin_naca4_result');
        $code = $f->rm_aero_basic_thin_naca4_u($mC, $pC, $alphaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['alpha_l0', 'cl', 'cm_le', 'cm_c4']);
    }

    /** Calls rm_aero_basic_thin_naca4_f32_u. */
    public static function thinNaca4F32U(Measured $m, Measured $p, Measured $alpha): MeasuredResult
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $mC = Marshal::measured('rm_measured_f32', $m);
        $pC = Marshal::measured('rm_measured_f32', $p);
        $alphaC = Marshal::measured('rm_measured_f32', $alpha);
        $out = Library::ffi()->new('rm_aero_basic_thin_naca4_result_f32');
        $code = $f->rm_aero_basic_thin_naca4_f32_u($mC, $pC, $alphaC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::fields($out, ['alpha_l0', 'cl', 'cm_le', 'cm_c4']);
    }

    /** Calls rm_aero_basic_mach_from_impact_pressure_u. */
    public static function machFromImpactPressureU(Measured $qc, Measured $staticPressure): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $qcC = Marshal::measured('rm_measured', $qc);
        $staticPressureC = Marshal::measured('rm_measured', $staticPressure);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_mach_from_impact_pressure_u($qcC, $staticPressureC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_mach_from_impact_pressure_f32_u. */
    public static function machFromImpactPressureF32U(Measured $qc, Measured $staticPressure): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $qcC = Marshal::measured('rm_measured_f32', $qc);
        $staticPressureC = Marshal::measured('rm_measured_f32', $staticPressure);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_mach_from_impact_pressure_f32_u($qcC, $staticPressureC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_cas_from_mach_u. */
    public static function casFromMachU(Measured $mach, Measured $staticPressure): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $machC = Marshal::measured('rm_measured', $mach);
        $staticPressureC = Marshal::measured('rm_measured', $staticPressure);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_cas_from_mach_u($machC, $staticPressureC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_cas_from_mach_f32_u. */
    public static function casFromMachF32U(Measured $mach, Measured $staticPressure): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $machC = Marshal::measured('rm_measured_f32', $mach);
        $staticPressureC = Marshal::measured('rm_measured_f32', $staticPressure);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_cas_from_mach_f32_u($machC, $staticPressureC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_tas_from_cas_u. */
    public static function tasFromCasU(Measured $cas, Measured $staticPressure, Measured $temperature): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $casC = Marshal::measured('rm_measured', $cas);
        $staticPressureC = Marshal::measured('rm_measured', $staticPressure);
        $temperatureC = Marshal::measured('rm_measured', $temperature);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_tas_from_cas_u($casC, $staticPressureC, $temperatureC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_tas_from_cas_f32_u. */
    public static function tasFromCasF32U(Measured $cas, Measured $staticPressure, Measured $temperature): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $casC = Marshal::measured('rm_measured_f32', $cas);
        $staticPressureC = Marshal::measured('rm_measured_f32', $staticPressure);
        $temperatureC = Marshal::measured('rm_measured_f32', $temperature);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_tas_from_cas_f32_u($casC, $staticPressureC, $temperatureC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_total_temperature_u. */
    public static function totalTemperatureU(Measured $staticTemperature, Measured $mach, Measured $recoveryFactor): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $staticTemperatureC = Marshal::measured('rm_measured', $staticTemperature);
        $machC = Marshal::measured('rm_measured', $mach);
        $recoveryFactorC = Marshal::measured('rm_measured', $recoveryFactor);
        $out = Library::ffi()->new('rm_measured_out');
        $code = $f->rm_aero_basic_total_temperature_u($staticTemperatureC, $machC, $recoveryFactorC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_total_temperature_f32_u. */
    public static function totalTemperatureF32U(Measured $staticTemperature, Measured $mach, Measured $recoveryFactor): MeasuredOut
    {
        $f = Library::ffi();
        $d = Library::ffi()->new('RmAerobasicErrorDetail');
        $staticTemperatureC = Marshal::measured('rm_measured_f32', $staticTemperature);
        $machC = Marshal::measured('rm_measured_f32', $mach);
        $recoveryFactorC = Marshal::measured('rm_measured_f32', $recoveryFactor);
        $out = Library::ffi()->new('rm_measured_out_f32');
        $code = $f->rm_aero_basic_total_temperature_f32_u($staticTemperatureC, $machC, $recoveryFactorC, FFI::addr($out), FFI::addr($d));
        Marshal::check($code, $d);
        return Marshal::measuredOut($out);
    }

    /** Calls rm_aero_basic_note_text. */
    public static function noteText(int $note): string
    {
        $f = Library::ffi();
        return $f->rm_aero_basic_note_text($note);
    }
}
