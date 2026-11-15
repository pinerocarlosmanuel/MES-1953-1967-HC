class SeccionesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[ acerca ]
  before_action :set_seccion, only: %i[ show edit update destroy ]
  before_action :admin_required, except: %i[ acerca ]

  def acerca
    @secciones = Seccion.publicas
  end

  def index
    @secciones = Seccion.order(:clave)
  end

  def show
  end

  def new
    @seccion = Seccion.new
  end

  def edit
  end

  def create
    @seccion = Seccion.new(seccion_params)

    if @seccion.save
      redirect_to @seccion, notice: "Sección creada correctamente."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @seccion.update(seccion_params)
      redirect_to @seccion, notice: "Sección actualizada correctamente.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @seccion.destroy!

    redirect_to secciones_path, notice: "Sección eliminada.", status: :see_other
  end

  private

  def set_seccion
    @seccion = Seccion.find(params.expect(:id))
  end

  def seccion_params
    params.expect(seccion: [ :clave, :titulo, :subtitulo, :cuerpo, :orden ])
  end
end
