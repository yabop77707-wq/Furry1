package com.yabop.colossalrampage;

import android.app.Activity;
import android.os.Bundle;
import android.opengl.GLSurfaceView;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.graphics.Color;
import android.graphics.Typeface;
import android.view.Gravity;

public class MainActivity extends Activity {
    private GameView game;
    private TextView hud;
    @Override public void onCreate(Bundle b) {
        super.onCreate(b);
        FrameLayout root = new FrameLayout(this);
        game = new GameView(this);
        root.addView(game);
        hud = new TextView(this);
        hud.setText("COLOSSAL RAMPAGE   •   DESTROY THE CITY");
        hud.setTextColor(Color.WHITE); hud.setTextSize(16); hud.setTypeface(Typeface.DEFAULT_BOLD);
        hud.setShadowLayer(5,2,2,Color.BLACK); hud.setPadding(22,16,22,12);
        FrameLayout.LayoutParams hp = new FrameLayout.LayoutParams(-2,-2,Gravity.TOP|Gravity.CENTER_HORIZONTAL);
        root.addView(hud,hp);
        setContentView(root);
    }
    @Override protected void onPause(){super.onPause();game.onPause();}
    @Override protected void onResume(){super.onResume();game.onResume();}

    class GameView extends GLSurfaceView {
        final CityRenderer renderer;
        float downX,downY;
        GameView(Activity a){super(a);setEGLContextClientVersion(2);renderer=new CityRenderer();setRenderer(renderer);setRenderMode(GLSurfaceView.RENDERMODE_CONTINUOUSLY);}
        @Override public boolean onTouchEvent(MotionEvent e){
            float x=e.getX()/getWidth(), y=e.getY()/getHeight();
            if(e.getAction()==MotionEvent.ACTION_DOWN){downX=x;downY=y;return true;}
            if(e.getAction()==MotionEvent.ACTION_MOVE){
                if(downX<0.48f){renderer.moveX=(x-downX)*2.5f;renderer.moveZ=(y-downY)*2.5f;}
                return true;
            }
            if(e.getAction()==MotionEvent.ACTION_UP){
                if(downX>0.68f && downY>0.48f) renderer.smash();
                else if(downX>0.48f && downY<0.55f) renderer.throwCar();
                renderer.moveX=renderer.moveZ=0; return true;
            }
            return true;
        }
    }
}
