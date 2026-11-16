#!/bin/bash

#SPACK SKIP TESTS

SKIP_TESTS_ALL_CPU="umap e4s-alc warpx"

SKIP_TESTS_ALL_CUDA="heffte-cuda  papi-cuda"
SKIP_TESTS_ALL_ROCM=""

SKIP_TESTS_aarch64_rocky_cpu=" zfp charliecloud e4s-cl gptune hdf5 hdf5-vol-async umap wps wrf hpx nwchem visit"
SKIP_TESTS_aarch64_rocky_cuda_90=""
SKIP_TESTS_aarch64_rocky_cuda_120="parsec-cuda"
SKIP_TESTS_aarch64_ubuntu_cpu="charliecloud darshan-util e4s-cl gptune hdf5 hdf5-vol-async plasma wps wrf hpx visit"
SKIP_TESTS_aarch64_ubuntu_cuda_90=""
SKIP_TESTS_aarch64_ubuntu_cuda_120=""

#dyninst: static initialization segfaults with libtbbmalloc_proxy. Rebuild without tbb and/or report to devs
SKIP_TESTS_ppc64le_ubuntu_cpu="arborx axom boost dyninst libunwind mercury raja bricks  darshan-util e4s-alc e4s-cl gasnet hdf5 hdf5-vol-async py-libensemble unifyfs warpx wps wrf libceed "
SKIP_TESTS_ppc64le_ubuntu_cuda_70=""


SKIP_TESTS_x86_64_rocky_cpu="charliecloud e4s-cl gptune hdf5 hdf5-vol-async variorum warpx wps wrf flecsi nwchem"
SKIP_TESTS_x86_64_rocky_cuda_90=" flecsi-cuda"
SKIP_TESTS_x86_64_rocky_cuda_120="flecsi-cuda"

SKIP_TESTS_x86_64_ubuntu_cpu="variorum charliecloud darshan-util e4s-cl gptune hdf5 hdf5-vol-async warpx wps wrf flecsi"

SKIP_TESTS_x86_64_ubuntu_cuda_80="libceed-cuda flecsi-cuda gromacs-cuda"
 
SKIP_TESTS_x86_64_ubuntu_cuda_90="flecsi-cuda"
SKIP_TESTS_x86_64_ubuntu_cuda_120="sundials-cuda flecsi-cuda"


SKIP_TESTS_x86_64_ubuntu_oneapi="charliecloud fortrilinos hpx variorum hdf5-vol-async  nekbone umap unifyfs"

#enabled: cabana-rocm
SKIP_TESTS_x86_64_ubuntu_rocm_90a="heffte-rocm tasmanian-rocm strumpack-rocm"

SKIP_TESTS_x86_64_ubuntu_rocm_942="heffte-rocm slate-rocm tasmanian-rocm strumpack-rocm"

#NON-SPACK SKIP TESTS
SKIP_NONSPACK_aarch64_rocky_cuda_90="tensorflow-cuda"
SKIP_NONSPACK_aarch64_rocky_cuda_120="tensorflow-cuda cv2 jax"
SKIP_NONSPACK_aarch64_ubuntu_cuda_90="tensorflow-cuda"
SKIP_NONSPACK_aarch64_ubuntu_cuda_120="tensorflow-cuda jax"
SKIP_NONSPACK_aarch64_ubuntu_cpu="tensorflow-cuda"

SKIP_NONSPACK_ppc64le_ubuntu_cpu="pytorch pytorch-cuda tensorflow tensorflow-cuda"
#Superlu dist cuda. Periodic?
SKIP_NONSPACK_ppc64le_ubuntu_cuda_70="pytorch-cuda superlu-dist-cuda"

SKIP_NONSPACK_x86_64_ubuntu_cuda_80="tensorflow"
SKIP_NONSPACK_x86_64_ubuntu_cuda_90="tensorflow"

SKIP_NONSPACK_x86_64_ubuntu_rocm_90a=""

SKIP_NONSPACK_x86_64_ubuntu_rocm_942="" 
