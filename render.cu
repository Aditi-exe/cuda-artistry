#include <iostream>
#include <fstream>

#define WIDTH 512
#define HEIGHT 512

__global__ void render(unsigned char* image) {
    int x = threadIdx.x + blockIdx.x * blockDim.x;
    int y = threadIdx.y + blockIdx.y * blockDim.y;

    if (x < WIDTH && y < HEIGHT) {
        int idx = y * WIDTH + x;
        image[idx] = (unsigned char)((x ^ y) & 0xFF); // Simple gradient
    }
}

int main(){
    size_t img_size = WIDTH * HEIGHT * sizeof(unsigned char);
    unsigned char* d_img;
    unsigned char* h_img = new unsigned char[WIDTH * HEIGHT];

    cudaMalloc(&d_img, img_size);

    dim3 threads(16, 16);
    dim3 blocks((WIDTH + threads.x - 1) / threads.x, (HEIGHT + threads.y - 1) / threads.y);
    render<<<blocks, threads>>>(d_img);

    // writing as a .pgm file (greyscale)
    std::ofstream file("output.pgm");
    file << "P2\n" << WIDTH << " " << HEIGHT << "\n255\n";
    for (int i = 0; i < WIDTH * HEIGHT; ++i){
        file << (int)h_img[i] << " ";
        if ((i + 1) % WIDTH == 0) file << "\n";
    }
    file.close();

    std::cout << "Image written to output.pgm\n";

    cudaFree(d_img);
    delete[] h_img;
    return 0;
}