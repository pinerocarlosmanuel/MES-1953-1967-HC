class EnlacesController < ApplicationController
  before_action :set_enlace, only: %i[ show edit update destroy ]
  before_action :admin_required

  def index
    @enlaces = Enlace.order(:seccion_id, :orden, :titulo)
  end

  def show
  end

  def new
    @enlace = Enlace.new
    @enlace.seccion_id = params.dig(:enlace, :seccion_id)
  end

  def edit
  end

  def create
    @enlace = build_enlace_with_seccion(enlace_params)

    if @enlace.save
      redirect_to @enlace, notice: "Enlace creado correctamente."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    @enlace.assign_attributes(enlace_params.except(:seccion_nombre))
    seccion = find_or_create_seccion(params.dig(:enlace, :seccion_nombre))
    @enlace.seccion = seccion if seccion

    if @enlace.save
      redirect_to @enlace, notice: "Enlace actualizado correctamente.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @enlace.destroy!

    redirect_to enlaces_path, notice: "Enlace eliminado.", status: :see_other
  end

  private

  def set_enlace
    @enlace = Enlace.find(params.expect(:id))
  end

  def enlace_params
    params.expect(enlace: [ :seccion_id, :seccion_nombre, :titulo, :url, :descripcion, :orden ])
  end

  def find_or_create_seccion(nombre)
    return nil if nombre.blank?
    Seccion.find_or_create_by!(titulo: nombre.strip) do |s|
      s.clave = nombre.strip.parameterize.underscore
      s.orden = Seccion.maximum(:orden).to_i + 1
    end
  end

  def build_enlace_with_seccion(attrs)
    seccion_nombre = attrs.delete(:seccion_nombre)
    enlace = Enlace.new(attrs)
    enlace.seccion = find_or_create_seccion(seccion_nombre) if seccion_nombre.present?
    enlace
  end
end
