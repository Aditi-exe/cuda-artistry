#include <iostream>
#include <fstream>
#include <cuda_runtime.h>

#define WIDTH 512
#define HEIGHT 512

__global__ void renderRGB(unsigned char* img){
    int x = threadIdx.x + blockIdx.x * blockDim.x;
    int y = threadIdx.y + blockIdx.y * blockDim.y;

    if (x < WIDTH && y < HEIGHT){
        int idx = (y * WIDTH + x) * 3 ; // 3 for RGB channels; 3 channels per pixel

        // colour patterns for RGB using x/y
        img[idx + 0] = (x ^ y) & 0xFF; // Red channel
        img[idx + 1] = (x * y) & 256; // Green channel
        img[idx + 2] = (255 - x + y) % 256; // Blue channel
    }
}


void printGPUInfo() {
    int device;
    cudaGetDevice(&device);

    cudaDeviceProp prop;
    cudaGetDeviceProperties(&prop, device);

    std::cout << "=== GPU Info ===\n";
    std::cout << "GPU: " << prop.name << "\n";
    std::cout << "Global memory: " << prop.totalGlobalMem / (1024 * 1024) << " MB\n";
    std::cout << "Shared memory per block: " << prop.sharedMemPerBlock / 1024 << " KB\n";
    std::cout << "Max threads per block: " << prop.maxThreadsPerBlock << "\n";
    std::cout << "Warp size: " << prop.warpSize << "\n\n";
}



int main(){

    printGPUInfo();

    size_t img_size = WIDTH * HEIGHT * 3 * sizeof(unsigned char);
    unsigned char* d_img;
    unsigned char* h_img = new unsigned char[WIDTH * HEIGHT * 3];

    cudaMalloc(&d_img, img_size);

    dim3 threads(16, 16);
    dim3 blocks((WIDTH + threads.x - 1) / threads.x, (HEIGHT + threads.y - 1) / threads.y);
    renderRGB<<<blocks, threads>>>(d_img);

    cudaMemcpy(h_img, d_img, img_size, cudaMemcpyDeviceToHost);

    // write to .ppm file (RGB)
    std::ofstream file("outputRGB.ppm");
    file << "P3\n" << WIDTH << " " << HEIGHT << "\n255\n";
    for (int i = 0; i < WIDTH * HEIGHT * 3; i += 3){
        file << (int)h_img[i] << " " // Red
             << (int)h_img[i + 1] << " " // Green
             << (int)h_img[i + 2] << "\n"; // Blue
    }
    file.close();

    std::cout << "RGB Image written to outputRGB.ppm\n";

    cudaFree(d_img);
    delete[] h_img;
    return 0;
}