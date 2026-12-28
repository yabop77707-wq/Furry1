package com.yabop.colossalrampage;

import android.opengl.GLES20;
import android.opengl.GLSurfaceView;
import android.opengl.Matrix;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.FloatBuffer;
import javax.microedition.khronos.egl.EGLConfig;
import javax.microedition.khronos.opengles.GL10;

final class CityRenderer implements GLSurfaceView.Renderer {
    volatile float moveX, moveZ;
    private int program, posHandle, colorHandle, mvpHandle;
    private FloatBuffer cube;
    private final float[] projection=new float[16], view=new float[16], model=new float[16], mvp=new float[16], temp=new float[16];
    private float playerX=0, playerZ=0, scale=1f;
    private int score=0, destroyed=0;
    private final Building[] buildings=new Building[36];
    private boolean carThrown=false;
    private float carX=0,carZ=0;
    private static final String VERT="uniform mat4 uMVP; attribute vec3 aPos; void main(){gl_Position=uMVP*vec4(aPos,1.0);}";
    private static final String FRAG="precision mediump float; uniform vec4 uColor; void main(){gl_FragColor=uColor;}";
    CityRenderer(){
        float[] v={-0.5f,-0.5f,-0.5f, 0.5f,-0.5f,-0.5f, 0.5f,0.5f,-0.5f, -0.5f,-0.5f,-0.5f,0.5f,0.5f,-0.5f,-0.5f,0.5f,-0.5f,
        -0.5f,-0.5f,0.5f,0.5f,0.5f,0.5f,0.5f,-0.5f,0.5f,-0.5f,-0.5f,0.5f,-0.5f,0.5f,0.5f,0.5f,0.5f,0.5f,
        -0.5f,-0.5f,-0.5f,-0.5f,0.5f,-0.5f,-0.5f,0.5f,0.5f,-0.5f,-0.5f,-0.5f,-0.5f,0.5f,0.5f,-0.5f,-0.5f,0.5f,
        0.5f,-0.5f,-0.5f,0.5f,-0.5f,0.5f,0.5f,0.5f,0.5f,0.5f,-0.5f,-0.5f,0.5f,0.5f,0.5f,0.5f,0.5f,-0.5f,
        -0.5f,0.5f,-0.5f,0.5f,0.5f,-0.5f,0.5f,0.5f,0.5f,-0.5f,0.5f,-0.5f,0.5f,0.5f,0.5f,-0.5f,0.5f,0.5f,
        -0.5f,-0.5f,-0.5f,0.5f,-0.5f,0.5f,0.5f,-0.5f,-0.5f,-0.5f,-0.5f,0.5f,0.5f,-0.5f,0.5f,-0.5f,-0.5f,0.5f};
        cube=ByteBuffer.allocateDirect(v.length*4).order(ByteOrder.nativeOrder()).asFloatBuffer();cube.put(v).position(0);
        int i=0;
        for(int z=0;z<6;z++)for(int x=0;x<6;x++){float h=1.5f+((x*7+z*11)%5)*0.55f;buildings[i++]=new Building((x-2.5f)*2.4f, (z-2.5f)*2.6f-4f,h);}
    }
    static class Building {float x,z,h;boolean alive=true;Building(float a,float b,float c){x=a;z=b;h=c;}}
    @Override public void onSurfaceCreated(GL10 gl,EGLConfig c){
        GLES20.glClearColor(0.42f,0.68f,0.82f,1);GLES20.glEnable(GLES20.GL_DEPTH_TEST);
        int vs=shader(GLES20.GL_VERTEX_SHADER,VERT), fs=shader(GLES20.GL_FRAGMENT_SHADER,FRAG);
        program=GLES20.glCreateProgram();GLES20.glAttachShader(program,vs);GLES20.glAttachShader(program,fs);GLES20.glLinkProgram(program);
        posHandle=GLES20.glGetAttribLocation(program,"aPos");colorHandle=GLES20.glGetUniformLocation(program,"uColor");mvpHandle=GLES20.glGetUniformLocation(program,"uMVP");
    }
    private int shader(int type,String src){int s=GLES20.glCreateShader(type);GLES20.glShaderSource(s,src);GLES20.glCompileShader(s);return s;}
    @Override public void onSurfaceChanged(GL10 gl,int w,int h){GLES20.glViewport(0,0,w,h);Matrix.perspectiveM(projection,0,58,(float)w/h,0.1f,100f);}
    @Override public void onDrawFrame(GL10 gl){
        GLES20.glClear(GLES20.GL_COLOR_BUFFER_BIT|GLES20.GL_DEPTH_BUFFER_BIT);
        playerX+=moveX*0.035f;playerZ+=moveZ*0.035f;playerX=Math.max(-8,Math.min(8,playerX));playerZ=Math.max(-13,Math.min(5,playerZ));
        Matrix.setLookAtM(view,0,playerX+10,9,playerZ+15,playerX,1.5f*scale,playerZ-3,0,1,0);
        draw(0,-0.3f,-4,40,0.5f,48,0.22f,0.42f,0.25f);
        for(Building b:buildings)if(b.alive)draw(b.x,b.h/2-0.25f,b.z,1.45f,b.h,1.5f,0.45f,0.48f,0.56f);
        // Original stylized giant creature assembled from simple 3D primitives.
        float p=scale;draw(playerX,1.2f*p,playerZ,0.85f*p,1.7f*p,0.65f*p,0.9f,0.48f,0.65f);
        draw(playerX,2.25f*p,playerZ-0.08f*p,0.95f*p,0.85f*p,0.85f*p,0.95f,0.62f,0.72f);
        draw(playerX-0.35f*p,2.42f*p,playerZ-0.48f*p,0.16f*p,0.24f*p,0.16f*p,0.08f,0.08f,0.1f);
        draw(playerX+0.35f*p,2.42f*p,playerZ-0.48f*p,0.16f*p,0.24f*p,0.16f,0.08f,0.08f,0.1f);
        if(carThrown){draw(carX,0.35f,carZ,1.2f,0.5f,0.65f,0.9f,0.25f,0.12f);carZ-=0.08f;if(carZ<playerZ-15)carThrown=false;}
    }
    private void draw(float x,float y,float z,float sx,float sy,float sz,float r,float g,float b){
        Matrix.setIdentityM(model,0);Matrix.translateM(model,0,x,y,z);Matrix.scaleM(model,0,sx,sy,sz);
        Matrix.multiplyMM(temp,0,view,0,model,0);Matrix.multiplyMM(mvp,0,projection,0,temp,0);
        GLES20.glUseProgram(program);cube.position(0);GLES20.glEnableVertexAttribArray(posHandle);
        GLES20.glVertexAttribPointer(posHandle,3,GLES20.GL_FLOAT,false,12,cube);
        GLES20.glUniformMatrix4fv(mvpHandle,1,false,mvp,0);GLES20.glUniform4f(colorHandle,r,g,b,1);
        GLES20.glDrawArrays(GLES20.GL_TRIANGLES,0,36);GLES20.glDisableVertexAttribArray(posHandle);
    }
    void smash(){
        for(Building b:buildings)if(b.alive&&Math.hypot(b.x-playerX,b.z-playerZ)<3.8f){b.alive=false;score+=100;destroyed++;scale=Math.min(2.8f,1f+destroyed*0.035f);}
    }
    void throwCar(){carThrown=true;carX=playerX;carZ=playerZ-1.5f;}
}
